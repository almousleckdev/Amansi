package com.amansi.regulars.application;

import com.amansi.booking.application.MissedBookingQuery;
import com.amansi.cartordering.application.GuestVisitsQuery;
import com.amansi.cartordering.domain.GuestVisits;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.loyalty.application.GuestLoyaltyQuery;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Objects;
import java.util.UUID;

@Service
public class RestaurantCustomerService {

    private final GuestVisitsQuery visits;
    private final MissedBookingQuery bookings;
    private final GuestLoyaltyQuery loyalty;
    private final CustomerProfileService customers;
    private final Clock clock;

    RestaurantCustomerService(
            GuestVisitsQuery visits, MissedBookingQuery bookings, GuestLoyaltyQuery loyalty,
            CustomerProfileService customers, Clock clock) {
        this.visits = visits;
        this.bookings = bookings;
        this.loyalty = loyalty;
        this.customers = customers;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.CUSTOMER_READ)
    public Page<RestaurantCustomer> list(boolean regularsOnly, PageRequest pageRequest) {
        var now = clock.instant();
        var page = visits.since(
            shownSince(), now.minus(RegularRule.RECENT), regularsOnly ? RegularRule.VISITS : 0, pageRequest);
        return new Page<>(described(page.items()), page.page(), page.size(), page.total());
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.CUSTOMER_READ)
    public RestaurantCustomerDetail get(UUID customerId) {
        var since = shownSince();
        return visits.of(customerId, since).stream()
            .flatMap(found -> described(List.of(found)).stream()).findFirst()
            .map(customer -> new RestaurantCustomerDetail(
                customer, visits.favouriteDishOf(customerId, since).orElse(null), bookings.missedBy(customerId, since)))
            .orElseThrow(() -> new ResourceNotFoundException("customer not found"));
    }

    private Instant shownSince() {
        return clock.instant().minus(RegularRule.SHOWN);
    }

    private List<RestaurantCustomer> described(List<GuestVisits> found) {
        var ids = found.stream().map(GuestVisits::customerId).toList();
        var faces = customers.facesOf(ids);
        var cards = loyalty.of(ids);
        return found.stream()
            .filter(guest -> faces.containsKey(guest.customerId()))
            .map(guest -> new RestaurantCustomer(
                Objects.requireNonNull(faces.get(guest.customerId())), guest, cards.get(guest.customerId())))
            .toList();
    }
}
