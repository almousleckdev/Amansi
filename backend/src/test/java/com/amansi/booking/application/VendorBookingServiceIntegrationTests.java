package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingCustomerDataEraser;
import com.amansi.booking.domain.BookingStatus;
import com.amansi.booking.domain.Occasion;
import com.amansi.booking.domain.VendorBookingView;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.application.ResolvedVendorStaffActor;
import com.amansi.vendormanagement.application.VendorStaffActorContext;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class VendorBookingServiceIntegrationTests extends PostgresIntegrationTest {

    private static final Instant NOW = Instant.parse("2026-10-04T10:00:00Z");
    private static final LocalDate DAY = LocalDate.of(2026, 10, 10);
    private static final Instant EVENING = Instant.parse("2026-10-10T19:00:00Z");
    private static final PhoneNumber PHONE = PhoneNumber.of("+22370000001");

    @TestConfiguration
    static class FixedClock {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(NOW, ZoneOffset.UTC);
        }
    }

    @Autowired
    BookingCustomerDataEraser customerData;

    @Autowired
    VendorBookingService vendor;

    @Autowired
    BookingService customers;

    StorefrontSeed seed;
    UUID businessA;
    UUID businessB;
    UUID locationA;
    UUID locationB;

    @BeforeEach
    void seedRestaurants() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        businessA = seed.business("Chez Awa", "ACTIVE");
        businessB = seed.business("Chez Bakary", "ACTIVE");
        locationA = seed.location(businessA, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
        locationB = seed.location(businessB, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(locationA, businessA, "08:00", "22:00");
        seed.hoursEveryDay(locationB, businessB, "08:00", "22:00");
        seed.bookingCapacity(locationA, 10);
        seed.bookingCapacity(locationB, 10);
    }

    @AfterEach
    void clearContexts() {
        TenantContext.clear();
        VendorStaffActorContext.clear();
        AuthenticatedActorContext.clear();
    }

    private <T> T asVendor(UUID business, VendorStaffRole role, Supplier<T> work) {
        TenantContext.set(TenantId.of(business));
        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), role));
        try {
            return work.get();
        } finally {
            VendorStaffActorContext.clear();
            TenantContext.clear();
        }
    }

    private <T> T owner(UUID business, Supplier<T> work) {
        return asVendor(business, VendorStaffRole.OWNER, work);
    }

    private Booking request(UUID location, int hour, int partySize) {
        var customer = UUID.randomUUID();
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return customers.request(customer, new NewBooking(
                location, DAY, LocalTime.of(hour, 0), partySize, Occasion.DINNER, null, PHONE, List.of(), List.of()));
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    @Test
    void theRestaurantAcceptsAPendingRequestAndTheGuestsNowCountAgainstTheSlot() {
        var booking = request(locationA, 19, 6);

        var accepted = owner(businessA, () -> vendor.accept(booking.id(), null));

        assertThat(accepted.status()).isEqualTo(BookingStatus.ACCEPTED);
        assertThat(accepted.respondedAt()).isEqualTo(NOW);
        assertThat(seed.bookingStatus(booking.id())).isEqualTo("ACCEPTED");
    }

    @Test
    void acceptingIsRefusedWhenTheSlotWouldBeOverbooked() {
        var first = request(locationA, 19, 6);
        var second = request(locationA, 19, 6);
        owner(businessA, () -> vendor.accept(first.id(), null));

        assertThatThrownBy(() -> owner(businessA, () -> vendor.accept(second.id(), null)))
            .isInstanceOf(DomainException.class)
            .hasMessageContaining("exceed")
            .extracting(error -> ((DomainException) error).code()).isEqualTo("BOOKING_SLOT_FULL");
        assertThat(seed.bookingStatus(second.id())).isEqualTo("PENDING");
    }

    @Test
    void theSeatsAreFreeAgainWhenTheVisitEnds() {
        var evening = request(locationA, 19, 8);
        var later = request(locationA, 21, 8);
        owner(businessA, () -> vendor.accept(evening.id(), null));

        assertThat(owner(businessA, () -> vendor.accept(later.id(), null)).status()).isEqualTo(BookingStatus.ACCEPTED);
    }

    @Test
    void theSeatsOfAVisitStayTakenUntilItEnds() {
        var evening = request(locationA, 19, 8);
        owner(businessA, () -> vendor.accept(evening.id(), null));

        assertThatThrownBy(() -> request(locationA, 20, 8))
            .isInstanceOf(DomainException.class)
            .extracting(error -> ((DomainException) error).code()).isEqualTo("BOOKING_SLOT_FULL");
        assertThatThrownBy(() -> request(locationA, 18, 8))
            .isInstanceOf(DomainException.class)
            .extracting(error -> ((DomainException) error).code()).isEqualTo("BOOKING_SLOT_FULL");
        assertThat(request(locationA, 20, 2).status()).isEqualTo(BookingStatus.PENDING);
    }

    @Test
    void acceptingIsRefusedWhenAnEarlierVisitStillHoldsTheSeats() {
        var evening = request(locationA, 19, 8);
        var overlapping = request(locationA, 20, 8);
        owner(businessA, () -> vendor.accept(evening.id(), null));

        assertThatThrownBy(() -> owner(businessA, () -> vendor.accept(overlapping.id(), null)))
            .isInstanceOf(DomainException.class)
            .extracting(error -> ((DomainException) error).code()).isEqualTo("BOOKING_SLOT_FULL");
        assertThat(seed.bookingStatus(overlapping.id())).isEqualTo("PENDING");
    }

    @Test
    void visitsThatFollowEachOtherDoNotAddUp() {
        var early = request(locationA, 17, 6);
        var late = request(locationA, 19, 6);
        var between = request(locationA, 18, 4);
        owner(businessA, () -> vendor.accept(early.id(), null));
        owner(businessA, () -> vendor.accept(late.id(), null));

        assertThat(owner(businessA, () -> vendor.accept(between.id(), null)).status()).isEqualTo(BookingStatus.ACCEPTED);
    }

    @Test
    void aFullSlotRefusesNewRequestsOnceBookingsAreAccepted() {
        var accepted = request(locationA, 19, 9);
        owner(businessA, () -> vendor.accept(accepted.id(), null));

        assertThatThrownBy(() -> request(locationA, 19, 2))
            .isInstanceOf(DomainException.class)
            .hasMessageContaining("full")
            .extracting(error -> ((DomainException) error).code()).isEqualTo("BOOKING_SLOT_FULL");
    }

    @Test
    void twoAcceptancesForTheSameTimeAtTheSameMomentOnlyOneWins() throws Exception {
        assertOnlyOneIsAccepted(request(locationA, 19, 6), request(locationA, 19, 6));
    }

    @Test
    void twoAcceptancesForOverlappingVisitsAtTheSameMomentOnlyOneWins() throws Exception {
        assertOnlyOneIsAccepted(request(locationA, 19, 6), request(locationA, 20, 6));
    }

    private void assertOnlyOneIsAccepted(Booking first, Booking second) throws Exception {
        var pool = Executors.newFixedThreadPool(2);
        var ready = new CountDownLatch(2);
        var go = new CountDownLatch(1);
        List<Callable<Boolean>> attempts = new ArrayList<>();
        for (var id : List.of(first.id(), second.id())) {
            attempts.add(() -> {
                ready.countDown();
                go.await(10, TimeUnit.SECONDS);
                try {
                    owner(businessA, () -> vendor.accept(id, null));
                    return true;
                } catch (DomainException refused) {
                    return false;
                }
            });
        }
        try {
            var futures = attempts.stream().map(pool::submit).toList();
            ready.await(10, TimeUnit.SECONDS);
            go.countDown();
            var successes = 0;
            for (var future : futures) {
                if (future.get(30, TimeUnit.SECONDS)) {
                    successes++;
                }
            }
            assertThat(successes).isEqualTo(1);
        } finally {
            pool.shutdownNow();
        }
        assertThat(List.of(seed.bookingStatus(first.id()), seed.bookingStatus(second.id())))
            .containsExactlyInAnyOrder("ACCEPTED", "PENDING");
    }

    @Test
    void aBookingCannotBeAcceptedTwice() {
        var booking = request(locationA, 19, 2);
        owner(businessA, () -> vendor.accept(booking.id(), null));

        assertThatThrownBy(() -> owner(businessA, () -> vendor.accept(booking.id(), null)))
            .isInstanceOf(ConflictException.class);
    }

    @Test
    void decliningNeedsAReasonAndRecordsIt() {
        var booking = request(locationA, 19, 2);

        assertThatThrownBy(() -> owner(businessA, () -> vendor.decline(booking.id(), " ")))
            .isInstanceOf(IllegalArgumentException.class);
        var declined = owner(businessA, () -> vendor.decline(booking.id(), "Complet ce soir"));

        assertThat(declined.status()).isEqualTo(BookingStatus.DECLINED);
        assertThat(declined.reason()).isEqualTo("Complet ce soir");
    }

    @Test
    void theRestaurantCancelsAnAcceptedBookingButNotAPendingOne() {
        var pending = request(locationA, 19, 2);
        var accepted = request(locationA, 20, 2);
        owner(businessA, () -> vendor.accept(accepted.id(), null));

        assertThatThrownBy(() -> owner(businessA, () -> vendor.cancel(pending.id(), "Fermé")))
            .isInstanceOf(ConflictException.class);
        var cancelled = owner(businessA, () -> vendor.cancel(accepted.id(), "Fermeture exceptionnelle"));

        assertThat(cancelled.status()).isEqualTo(BookingStatus.CANCELLED);
        assertThat(cancelled.reason()).isEqualTo("Fermeture exceptionnelle");
    }

    @Test
    void theHistoryStaysReadableAfterACustomerDeletesTheirAccount() {
        var booking = request(locationA, 19, 2);
        customerData.eraseFor(booking.customerId());

        var requests = owner(businessA, () -> vendor.list(VendorBookingView.REQUESTS, PageRequest.of(0, 20, 50)));

        assertThat(requests.items()).singleElement().satisfies(erased -> {
            assertThat(erased.contactPhone()).isEqualTo(PhoneNumber.erasedFor(booking.customerId()));
            assertThat(erased.note()).isNull();
        });
    }

    @Test
    void aCancelledAcceptedBookingGivesItsSeatsBack() {
        var big = request(locationA, 19, 9);
        owner(businessA, () -> vendor.accept(big.id(), null));
        owner(businessA, () -> vendor.cancel(big.id(), "Fermeture"));

        assertThat(request(locationA, 19, 9).status()).isEqualTo(BookingStatus.PENDING);
    }

    @Test
    void aBusinessNeverSeesOrChangesAnotherBusinessesBookings() {
        var mine = request(locationA, 19, 2);
        var theirs = request(locationB, 19, 2);

        var myList = owner(businessA, () -> vendor.list(VendorBookingView.REQUESTS, PageRequest.of(0, 20, 50)));

        assertThat(myList.items()).extracting(Booking::id).containsExactly(mine.id());
        assertThatThrownBy(() -> owner(businessA, () -> vendor.get(theirs.id())))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> owner(businessA, () -> vendor.accept(theirs.id(), null)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> owner(businessA, () -> vendor.decline(theirs.id(), "Non")))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThat(seed.bookingStatus(theirs.id())).isEqualTo("PENDING");
    }

    @Test
    void theThreeViewsSeparateRequestsUpcomingAndHistory() {
        var request = request(locationA, 12, 2);
        var toAccept = request(locationA, 13, 2);
        var toDecline = request(locationA, 14, 2);
        owner(businessA, () -> vendor.accept(toAccept.id(), null));
        owner(businessA, () -> vendor.decline(toDecline.id(), "Non"));
        seed.booking(UUID.randomUUID(), businessA, locationA, NOW.minusSeconds(86_400), 2, "ACCEPTED");

        var requests = owner(businessA, () -> vendor.list(VendorBookingView.REQUESTS, PageRequest.of(0, 20, 50)));
        var upcoming = owner(businessA, () -> vendor.list(VendorBookingView.UPCOMING, PageRequest.of(0, 20, 50)));
        var history = owner(businessA, () -> vendor.list(VendorBookingView.HISTORY, PageRequest.of(0, 20, 50)));
        var counts = owner(businessA, vendor::counts);

        assertThat(requests.items()).extracting(Booking::id).containsExactly(request.id());
        assertThat(upcoming.items()).extracting(Booking::id).containsExactly(toAccept.id());
        assertThat(history.items()).hasSize(2);
        assertThat(history.items()).extracting(Booking::status)
            .containsExactlyInAnyOrder(BookingStatus.ACCEPTED, BookingStatus.DECLINED);
        assertThat(counts).containsEntry(VendorBookingView.REQUESTS, 1L)
            .containsEntry(VendorBookingView.UPCOMING, 1L)
            .containsEntry(VendorBookingView.HISTORY, 2L);
    }

    @Test
    void upcomingAndRequestsAreSoonestFirstAndHistoryIsMostRecentFirst() {
        var later = request(locationA, 20, 2);
        var sooner = request(locationA, 12, 2);
        var oldest = seed.booking(UUID.randomUUID(), businessA, locationA, NOW.minusSeconds(3 * 86_400), 2, "ACCEPTED");
        var recent = seed.booking(UUID.randomUUID(), businessA, locationA, NOW.minusSeconds(86_400), 2, "ACCEPTED");

        var requests = owner(businessA, () -> vendor.list(VendorBookingView.REQUESTS, PageRequest.of(0, 20, 50)));
        var history = owner(businessA, () -> vendor.list(VendorBookingView.HISTORY, PageRequest.of(0, 20, 50)));

        assertThat(requests.items()).extracting(Booking::id).containsExactly(sooner.id(), later.id());
        assertThat(history.items()).extracting(Booking::id).containsExactly(recent, oldest);
    }

    @Test
    void aRequestWhoseTimeHasPassedCanNoLongerBeAnswered() {
        var past = seed.booking(UUID.randomUUID(), businessA, locationA, NOW.minusSeconds(3600), 2, "PENDING");

        assertThatThrownBy(() -> owner(businessA, () -> vendor.accept(past, null))).isInstanceOf(DomainException.class);
        assertThat(owner(businessA, () -> vendor.list(VendorBookingView.REQUESTS, PageRequest.of(0, 20, 50))).items())
            .isEmpty();
    }

    @Test
    void aStaffMemberCanHandleBookings() {
        var booking = request(locationA, 19, 2);

        var accepted = asVendor(businessA, VendorStaffRole.STAFF, () -> vendor.accept(booking.id(), null));

        assertThat(accepted.status()).isEqualTo(BookingStatus.ACCEPTED);
    }

    @Test
    void theBookingShowsTheGuestsContactToTheRestaurant() {
        var booking = request(locationA, 19, 4);

        var seen = owner(businessA, () -> vendor.get(booking.id()));

        assertThat(seen.contactPhone()).isEqualTo(PHONE);
        assertThat(seen.partySize()).isEqualTo(4);
        assertThat(seen.startsAt()).isEqualTo(EVENING);
    }

    @Test
    void aBookingTheCustomerDeletedIsStillInTheRestaurantsHistory() {
        var id = seed.booking(UUID.randomUUID(), businessA, locationA, NOW.minusSeconds(86_400), 2, "ACCEPTED");
        seed.hideBookingFromCustomer(id);

        var history = owner(businessA, () -> vendor.list(VendorBookingView.HISTORY, PageRequest.of(0, 20, 50)));

        assertThat(history.items()).extracting(Booking::id).contains(id);
        assertThat(owner(businessA, () -> vendor.get(id)).hiddenByCustomer()).isTrue();
    }
}
