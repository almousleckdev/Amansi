package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingItem;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.BookingSlot;
import com.amansi.booking.domain.BookingStatus;
import com.amansi.booking.domain.ChosenOption;
import com.amansi.catalog.application.PublicProduct;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.BookableLocation;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class BookingService {

    private final BookingLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final BookingCapacityReader capacity;
    private final BookingPolicies policies;
    private final ExtraChoice extras;
    private final BookingTransactions transactions;
    private final Clock clock;

    public BookingService(
            BookingLocationQueryService locations, StorefrontMenuQueryService menus, BookingCapacityReader capacity,
            BookingPolicies policies, ExtraChoice extras, BookingTransactions transactions, Clock clock) {
        this.locations = locations;
        this.menus = menus;
        this.capacity = capacity;
        this.policies = policies;
        this.extras = extras;
        this.transactions = transactions;
        this.clock = clock;
    }

    public Booking request(UUID customerId, NewBooking request) {
        var location = bookableLocation(request.locationId());
        var plan = plan(location, request.date(), request.time(), request.partySize(), request.items(), null);
        var booking = Booking.request(
            customerId, location.businessId(), location.id(), location.name(), location.businessDisplayName(),
            plan.startsAt(), location.visit(), request.partySize(), request.occasion(), request.note(), request.contactPhone(),
            plan.items(), extras.of(location.id(), request.date(), request.extras()), plan.now());
        return transactions.insert(booking, plan.slot());
    }

    public Booking revise(UUID bookingId, BookingRevision revision) {
        var existing = transactions.get(bookingId);
        var location = bookableLocation(existing.locationId());
        var plan = plan(location, revision.date(), revision.time(), revision.partySize(), revision.items(), existing.id());
        var chosenExtras = extras.changedTo(existing, revision.date(), revision.extras());
        return transactions.revise(
            bookingId, plan.slot(),
            booking -> booking.revise(
                plan.now(), plan.startsAt(), location.visit(), revision.partySize(), revision.occasion(), revision.note(),
                revision.contactPhone(), plan.items(), chosenExtras));
    }

    public Page<Booking> list(@Nullable UUID locationId, PageRequest pageRequest) {
        return transactions.list(locationId, pageRequest);
    }

    public Booking get(UUID bookingId) {
        return transactions.get(bookingId);
    }

    public GuestTables tablesOf(List<Booking> bookings) {
        var accepted = bookings.stream()
            .filter(booking -> booking.status() == BookingStatus.ACCEPTED).map(Booking::id).toList();
        return new GuestTables(
            TablesByBooking.of(transactions.tablesOf(accepted), locations::tablesShownToGuests),
            transactions.tableMovesOf(accepted));
    }

    public void delete(UUID bookingId) {
        transactions.delete(bookingId);
    }

    public Booking confirm(UUID bookingId) {
        return transactions.confirm(bookingId);
    }

    public Booking cancel(UUID bookingId, String reason) {
        return transactions.cancel(bookingId, reason);
    }

    private BookableLocation bookableLocation(UUID locationId) {
        var location = locations.find(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        if (!location.takesBookings()) {
            throw new BookingRuleViolation(BookingRuleViolationReason.NOT_ACCEPTING, "this restaurant does not take bookings");
        }
        return location;
    }

    private BookingServicePlan plan(
            BookableLocation location, LocalDate date, LocalTime time, int partySize, List<RequestedItem> requested,
            @Nullable UUID ownBookingId) {
        var zone = location.zone();
        var now = clock.instant();
        var startsAt = date.atTime(time).atZone(zone).toInstant();
        policies.of(location).requireBookable(now, startsAt, partySize, zone);
        if (!location.welcomesArrivalAt(startsAt)) {
            throw new BookingRuleViolation(BookingRuleViolationReason.CLOSED, "the restaurant is closed or about to close at that time");
        }
        var slot = BookingSlot.containing(startsAt, zone);
        requireRoom(location, startsAt, partySize, ownBookingId);
        return new BookingServicePlan(now, startsAt, slot, itemsOf(location, requested));
    }

    private void requireRoom(BookableLocation location, Instant startsAt, int partySize, @Nullable UUID ownBookingId) {
        var endsAt = startsAt.plus(location.visit());
        var occupancy = capacity.occupancyBetween(location.id(), startsAt, endsAt, ownBookingId);
        if (!SeatingPlans.of(location.seating()).hasRoomFor(partySize, occupancy, startsAt, endsAt)) {
            throw new BookingRuleViolation(BookingRuleViolationReason.SLOT_FULL, "this time slot is full");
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
            throw new BookingRuleViolation(BookingRuleViolationReason.UNKNOWN_DISH, "a chosen dish is not on the menu");
        }
        var optionIds = new LinkedHashSet<>(requested.optionIds());
        try {
            var unitPrice = product.spec().unitPriceFor(optionIds);
            var chosen = product.optionGroups().stream()
                .flatMap(group -> group.options().stream())
                .filter(option -> optionIds.contains(option.id()))
                .map(option -> new ChosenOption(option.id(), option.name(), option.priceDelta()))
                .toList();
            return new BookingItem(
                product.id(), product.name(), unitPrice, requested.quantity(), chosen,
                product.imageUrls().isEmpty() ? null : product.imageUrls().get(0));
        } catch (IllegalArgumentException invalid) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.INVALID_OPTIONS, "the chosen options are not valid for " + product.name());
        }
    }
}
