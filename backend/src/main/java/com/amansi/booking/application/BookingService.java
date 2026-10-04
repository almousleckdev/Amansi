package com.amansi.booking.application;

import com.amansi.booking.application.NewBooking.RequestedItem;
import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingItem;
import com.amansi.booking.domain.BookingItem.ChosenOption;
import com.amansi.booking.domain.BookingPolicy;
import com.amansi.booking.domain.BookingSlot;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolation.Reason;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.BookingLocationQueryService.BookableLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class BookingService {

    private final BookingLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final BookingCapacityReader capacity;
    private final BookingPolicy policy;
    private final BookingTransactions transactions;
    private final Clock clock;

    public BookingService(
            BookingLocationQueryService locations, StorefrontMenuQueryService menus, BookingCapacityReader capacity,
            BookingPolicy policy, BookingTransactions transactions, Clock clock) {
        this.locations = locations;
        this.menus = menus;
        this.capacity = capacity;
        this.policy = policy;
        this.transactions = transactions;
        this.clock = clock;
    }

    public Booking request(UUID customerId, NewBooking request) {
        var location = locations.find(request.locationId())
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + request.locationId()));
        if (!location.takesBookings()) {
            throw new BookingRuleViolation(Reason.NOT_ACCEPTING, "this restaurant does not take bookings");
        }
        var zone = location.zone();
        var now = clock.instant();
        var startsAt = request.date().atTime(request.time()).atZone(zone).toInstant();
        policy.requireBookable(now, startsAt, request.partySize(), zone);
        if (!location.isOpenAt(startsAt)) {
            throw new BookingRuleViolation(Reason.CLOSED, "the restaurant is closed at that time");
        }
        var slot = BookingSlot.containing(startsAt, zone);
        requireRoom(location, slot, request.partySize());
        var items = itemsOf(location, request.items());
        var booking = Booking.request(
            customerId, location.businessId(), location.id(), location.name(), location.businessDisplayName(), startsAt,
            request.partySize(), request.occasion(), request.note(), request.contactPhone(), items, now);
        return transactions.insert(booking, slot);
    }

    public Page<Booking> list(@Nullable UUID locationId, PageRequest pageRequest) {
        return transactions.list(locationId, pageRequest);
    }

    public Booking get(UUID bookingId) {
        return transactions.get(bookingId);
    }

    public Booking cancel(UUID bookingId) {
        return transactions.cancel(bookingId);
    }

    private void requireRoom(BookableLocation location, BookingSlot slot, int partySize) {
        var accepted = capacity.acceptedGuests(location.id(), slot);
        if (accepted + partySize > location.capacityPerSlot()) {
            throw new BookingRuleViolation(Reason.SLOT_FULL, "this time slot is full");
        }
    }

    private List<BookingItem> itemsOf(BookableLocation location, List<RequestedItem> requested) {
        if (requested.isEmpty()) {
            return List.of();
        }
        var products = menus.menuOf(location.businessId()).productsById();
        return requested.stream().map(item -> itemOf(products, item)).toList();
    }

    private static BookingItem itemOf(Map<UUID, PublicProduct> products, RequestedItem requested) {
        var product = products.get(requested.productId());
        if (product == null) {
            throw new BookingRuleViolation(Reason.UNKNOWN_DISH, "a chosen dish is not on the menu");
        }
        var optionIds = new LinkedHashSet<>(requested.optionIds());
        try {
            var unitPrice = product.spec().unitPriceFor(optionIds);
            var chosen = product.optionGroups().stream()
                .flatMap(group -> group.options().stream())
                .filter(option -> optionIds.contains(option.id()))
                .map(option -> new ChosenOption(option.id(), option.name(), option.priceDelta()))
                .toList();
            return new BookingItem(product.id(), product.name(), unitPrice, requested.quantity(), chosen);
        } catch (IllegalArgumentException invalid) {
            throw new BookingRuleViolation(
                Reason.INVALID_OPTIONS, "the chosen options are not valid for " + product.name());
        }
    }
}
