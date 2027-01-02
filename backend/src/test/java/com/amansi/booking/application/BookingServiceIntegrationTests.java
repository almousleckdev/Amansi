package com.amansi.booking.application;

import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.booking.application.RequestedItem;
import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.BookingStatus;
import com.amansi.booking.domain.Occasion;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.AccountInbox;
import com.amansi.testsupport.StorefrontSeed;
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
import java.util.List;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class BookingServiceIntegrationTests extends PostgresIntegrationTest {

    private static final Instant NOW = Instant.parse("2026-10-04T10:00:00Z");
    private static final LocalDate DAY = LocalDate.of(2026, 10, 10);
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
    BookingService service;

    @Autowired
    BookingSlotService slots;

    @Autowired
    AccountNotificationService notifications;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID riz;
    UUID regular;
    UUID large;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "CLOSED", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        seed.bookingCapacity(location, 40);
        var category = seed.category("Mains", "ACTIVE");
        riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var size = seed.optionGroup(business, riz, "Size", true, 1, 1, 1);
        regular = seed.option(business, size, "Regular", 0, 1);
        large = seed.option(business, size, "Large", 500, 2);
    }

    @AfterEach
    void clearActor() {
        AuthenticatedActorContext.clear();
    }

    private <T> T asCustomer(UUID customer, Supplier<T> action) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return action.get();
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private NewBooking request(int hour, int partySize, List<RequestedItem> items) {
        return new NewBooking(
            location, DAY, LocalTime.of(hour, 0), partySize, Occasion.BIRTHDAY, "Un gâteau", PHONE, items, List.of());
    }

    private Booking book(UUID customer, int hour, int partySize) {
        return asCustomer(customer, () -> service.request(customer, request(hour, partySize, List.of())));
    }

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    @Test
    void aRequestIsStoredAsPendingWithTheRestaurantSnapshot() {
        var customer = UUID.randomUUID();

        var booking = book(customer, 19, 6);

        assertThat(booking.status()).isEqualTo(BookingStatus.PENDING);
        assertThat(booking.partySize()).isEqualTo(6);
        assertThat(booking.startsAt()).isEqualTo(Instant.parse("2026-10-10T19:00:00Z"));
        assertThat(booking.locationName()).isEqualTo("Awa Hamdallaye");
        assertThat(booking.businessDisplayName()).isEqualTo("Chez Awa");
        assertThat(booking.businessId()).isEqualTo(business);
        assertThat(booking.occasion()).isEqualTo(Occasion.BIRTHDAY);
        assertThat(booking.note()).isEqualTo("Un gâteau");
        var stored = asCustomer(customer, () -> service.get(booking.id()));
        assertThat(stored.status()).isEqualTo(BookingStatus.PENDING);
        assertThat(stored.contactPhone()).isEqualTo(PHONE);
    }

    @Test
    void preOrderedDishesAreSnapshottedWithTheirOptionPrices() {
        var customer = UUID.randomUUID();

        var booking = asCustomer(customer, () -> service.request(
            customer, request(19, 4, List.of(new RequestedItem(riz, List.of(large), 3)))));

        var stored = asCustomer(customer, () -> service.get(booking.id()));
        assertThat(stored.items()).singleElement().satisfies(item -> {
            assertThat(item.productName()).isEqualTo("Riz gras");
            assertThat(item.quantity()).isEqualTo(3);
            assertThat(item.unitPrice()).isEqualTo(xof(3000));
            assertThat(item.options()).singleElement().satisfies(option -> {
                assertThat(option.name()).isEqualTo("Large");
                assertThat(option.priceDelta()).isEqualTo(xof(500));
            });
        });
        assertThat(stored.estimatedTotal()).isEqualTo(xof(9000));
    }

    @Test
    void aDishWithoutItsRequiredOptionIsRefused() {
        var customer = UUID.randomUUID();

        assertThatThrownBy(() -> asCustomer(customer, () -> service.request(
                customer, request(19, 4, List.of(new RequestedItem(riz, List.of(), 1))))))
            .isInstanceOf(BookingRuleViolation.class)
            .hasMessageContaining("Riz gras")
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.INVALID_OPTIONS);
    }

    @Test
    void aDishFromAnotherRestaurantIsRefused() {
        var otherBusiness = seed.business("Chez Bakary", "ACTIVE");
        var otherProduct = seed.product(otherBusiness, seed.category("Starters", "ACTIVE"), "Salade", 1500, "ACTIVE");
        var customer = UUID.randomUUID();

        assertThatThrownBy(() -> asCustomer(customer, () -> service.request(
                customer, request(19, 4, List.of(new RequestedItem(otherProduct, List.of(), 1))))))
            .isInstanceOf(BookingRuleViolation.class)
            .hasMessageContaining("not on the menu")
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.UNKNOWN_DISH);
    }

    @Test
    void aLocationWithoutSeatingCapacityDoesNotTakeBookings() {
        seed.bookingCapacity(location, 0);

        assertThatThrownBy(() -> book(UUID.randomUUID(), 19, 2))
            .isInstanceOf(BookingRuleViolation.class)
            .hasMessageContaining("does not take bookings")
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.NOT_ACCEPTING);
        assertThat(slots.slotsFor(location, DAY, 2)).isEmpty();
    }

    @Test
    void aTimeOutsideTheOpeningHoursIsRefused() {
        assertThatThrownBy(() -> book(UUID.randomUUID(), 23, 2))
            .isInstanceOf(BookingRuleViolation.class)
            .hasMessageContaining("closed")
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.CLOSED);
        assertThatThrownBy(() -> book(UUID.randomUUID(), 6, 2)).isInstanceOf(BookingRuleViolation.class);
    }

    @Test
    void theManualClosedToggleDoesNotBlockAFutureBooking() {
        assertThat(book(UUID.randomUUID(), 19, 2).status()).isEqualTo(BookingStatus.PENDING);
    }

    @Test
    void aBookingMustRespectTheLeadTimeAndTheMaximumPartySize() {
        var tooSoon = new NewBooking(location, LocalDate.of(2026, 10, 4), LocalTime.of(11, 0), 2, Occasion.DINNER, null, PHONE, List.of(), List.of());
        var customer = UUID.randomUUID();

        assertThatThrownBy(() -> asCustomer(customer, () -> service.request(customer, tooSoon)))
            .isInstanceOf(BookingRuleViolation.class);
        assertThatThrownBy(() -> book(customer, 19, 21)).isInstanceOf(BookingRuleViolation.class);
    }

    @Test
    void aSecondOpenBookingForTheSameSlotIsAConflict() {
        var customer = UUID.randomUUID();
        book(customer, 19, 2);

        assertThatThrownBy(() -> book(customer, 19, 3)).isInstanceOf(ConflictException.class);
        assertThat(book(customer, 20, 3).status()).isEqualTo(BookingStatus.PENDING);
    }

    @Test
    void aCancelledBookingFreesTheSlotForTheSameCustomer() {
        var customer = UUID.randomUUID();
        var first = book(customer, 19, 2);
        asCustomer(customer, () -> service.cancel(first.id(), "Imprévu"));

        assertThat(book(customer, 19, 2).status()).isEqualTo(BookingStatus.PENDING);
    }

    @Test
    void aCustomerSeesOnlyTheirOwnBookings() {
        var awa = UUID.randomUUID();
        var moussa = UUID.randomUUID();
        var awaBooking = book(awa, 19, 2);
        book(moussa, 19, 5);

        var awaList = asCustomer(awa, () -> service.list(null, PageRequest.of(0, 20, 50)));

        assertThat(awaList.items()).extracting(Booking::id).containsExactly(awaBooking.id());
        assertThatThrownBy(() -> asCustomer(moussa, () -> service.get(awaBooking.id())))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> asCustomer(moussa, () -> service.cancel(awaBooking.id(), "Imprévu")))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThat(asCustomer(awa, () -> service.get(awaBooking.id())).status()).isEqualTo(BookingStatus.PENDING);
    }

    @Test
    void theListCanBeLimitedToOneRestaurantLocationNewestFirst() {
        var customer = UUID.randomUUID();
        var later = book(customer, 20, 2);
        var earlier = book(customer, 12, 2);
        var otherLocation = seed.location(business, "Awa ACI", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(otherLocation, business, "08:00", "22:00");
        seed.bookingCapacity(otherLocation, 10);
        asCustomer(customer, () -> service.request(customer, new NewBooking(
            otherLocation, DAY, LocalTime.of(19, 0), 2, Occasion.DINNER, null, PHONE, List.of(), List.of())));

        var here = asCustomer(customer, () -> service.list(location, PageRequest.of(0, 20, 50)));

        assertThat(here.items()).extracting(Booking::id).containsExactly(later.id(), earlier.id());
        assertThat(asCustomer(customer, () -> service.list(null, PageRequest.of(0, 20, 50))).total()).isEqualTo(3);
    }

    @Test
    void theSlotsOfADayListOpenHoursWithTheSeatsLeft() {
        var slotsOfTheDay = slots.slotsFor(location, DAY, 4);

        assertThat(slotsOfTheDay).hasSize(27);
        assertThat(slotsOfTheDay.get(0).startsAt()).isEqualTo(Instant.parse("2026-10-10T08:00:00Z"));
        assertThat(slotsOfTheDay.get(26).startsAt()).isEqualTo(Instant.parse("2026-10-10T21:00:00Z"));
        assertThat(slotsOfTheDay).allSatisfy(slot -> {
            assertThat(slot.available()).isTrue();
            assertThat(slot.remainingSeats()).isEqualTo(40);
        });
    }

    @Test
    void aPartyBiggerThanTheSeatsLeftMakesTheSlotUnavailable() {
        var slot = slots.slotsFor(location, DAY, 20).get(22);

        assertThat(slot.available()).isTrue();
        seed.bookingCapacity(location, 10);

        assertThat(slots.slotsFor(location, DAY, 20)).allSatisfy(each -> assertThat(each.available()).isFalse());
        assertThat(slots.slotsFor(location, DAY, 5)).allSatisfy(each -> assertThat(each.available()).isTrue());
    }

    @Test
    void aVisitTakesItsSeatsFromEveryStartItOverlaps() {
        seed.booking(UUID.randomUUID(), business, location, Instant.parse("2026-10-10T19:00:00Z"), 30, "ACCEPTED");

        var evening = slots.slotsFor(location, DAY, 20).subList(18, 27);

        assertThat(evening).extracting(SlotAvailability::remainingSeats).containsExactly(40, 10, 10, 10, 10, 10, 10, 10, 40);
        assertThat(evening).extracting(SlotAvailability::available).containsExactly(
            true, false, false, false, false, false, false, false, true);
    }

    @Test
    void aVisitThatStartedBeforeMidnightStillHoldsItsSeatsTheNextDay() {
        var night = seed.location(business, "Awa Nuit", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(night, business, "18:00", "03:00");
        seed.bookingCapacity(night, 40);
        seed.booking(UUID.randomUUID(), business, night, Instant.parse("2026-10-09T23:00:00Z"), 30, "ACCEPTED");

        var midnight = slots.slotsFor(night, DAY, 2).get(0);

        assertThat(midnight.startsAt()).isEqualTo(Instant.parse("2026-10-10T00:00:00Z"));
        assertThat(midnight.remainingSeats()).isEqualTo(10);
    }

    @Test
    void daysBeyondTheBookingWindowAreListedButNotAvailable() {
        var farAway = slots.slotsFor(location, LocalDate.of(2027, 1, 20), 2);

        assertThat(farAway).isNotEmpty().allSatisfy(slot -> assertThat(slot.available()).isFalse());
    }

    @Test
    void anUnknownLocationHasNoSlots() {
        assertThatThrownBy(() -> slots.slotsFor(UUID.randomUUID(), DAY, 2)).isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void aBookingAtASuspendedRestaurantLooksLikeAnUnknownLocation() {
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var hidden = seed.location(suspended, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
        seed.bookingCapacity(hidden, 10);
        var customer = UUID.randomUUID();

        assertThatThrownBy(() -> asCustomer(customer, () -> service.request(customer, new NewBooking(
                hidden, DAY, LocalTime.of(19, 0), 2, Occasion.DINNER, null, PHONE, List.of(), List.of()))))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    private BookingRevision revision(int hour, int partySize, String note, List<RequestedItem> items) {
        return new BookingRevision(DAY, LocalTime.of(hour, 0), partySize, Occasion.ANNIVERSARY, note, PHONE, items, null);
    }

    private Booking revise(UUID customer, UUID bookingId, BookingRevision revision) {
        return asCustomer(customer, () -> service.revise(bookingId, revision));
    }

    @Test
    void aCustomerChangesTheTimeGuestsNoteAndDishesOfTheirRequest() {
        var customer = UUID.randomUUID();
        var booking = asCustomer(customer, () -> service.request(
            customer, request(19, 4, List.of(new RequestedItem(riz, List.of(regular), 1)))));

        revise(customer, booking.id(), revision(20, 6, "Près de la fenêtre", List.of(new RequestedItem(riz, List.of(large), 2))));

        var stored = asCustomer(customer, () -> service.get(booking.id()));
        assertThat(stored.id()).isEqualTo(booking.id());
        assertThat(stored.startsAt()).isEqualTo(Instant.parse("2026-10-10T20:00:00Z"));
        assertThat(stored.partySize()).isEqualTo(6);
        assertThat(stored.occasion()).isEqualTo(Occasion.ANNIVERSARY);
        assertThat(stored.note()).isEqualTo("Près de la fenêtre");
        assertThat(stored.status()).isEqualTo(BookingStatus.PENDING);
        assertThat(stored.items()).singleElement().satisfies(item -> {
            assertThat(item.quantity()).isEqualTo(2);
            assertThat(item.options()).singleElement().satisfies(option -> assertThat(option.name()).isEqualTo("Large"));
        });
        assertThat(stored.estimatedTotal()).isEqualTo(xof(6000));
    }

    @Test
    void revisingAnAcceptedBookingReleasesItsSeatsAndAsksTheRestaurantAgain() {
        var customer = UUID.randomUUID();
        var booking = book(customer, 19, 20);
        seed.setBookingStatus(booking.id(), "ACCEPTED");
        assertThat(slots.slotsFor(location, DAY, 4).get(22).remainingSeats()).isEqualTo(20);

        revise(customer, booking.id(), revision(19, 18, null, List.of()));

        assertThat(seed.bookingStatus(booking.id())).isEqualTo("PENDING");
        assertThat(slots.slotsFor(location, DAY, 4).get(22).remainingSeats()).isEqualTo(40);
    }

    @Test
    void aRevisionIsCheckedAgainstTheSeatsOthersHaveAlreadyBeenPromised() {
        var other = UUID.randomUUID();
        seed.booking(other, business, location, Instant.parse("2026-10-10T20:00:00Z"), 30, "ACCEPTED");
        var customer = UUID.randomUUID();
        var booking = book(customer, 19, 5);

        assertThatThrownBy(() -> revise(customer, booking.id(), revision(20, 11, null, List.of())))
            .isInstanceOf(BookingRuleViolation.class)
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.SLOT_FULL);
        assertThat(revise(customer, booking.id(), revision(20, 10, null, List.of())).partySize()).isEqualTo(10);
    }

    @Test
    void aRevisionMustRespectOpeningHoursLeadTimeAndPartySize() {
        var customer = UUID.randomUUID();
        var booking = book(customer, 19, 2);

        assertThatThrownBy(() -> revise(customer, booking.id(), revision(23, 2, null, List.of())))
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.CLOSED);
        assertThatThrownBy(() -> revise(customer, booking.id(), revision(19, 21, null, List.of())))
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.PARTY_SIZE);
        var tooSoon = new BookingRevision(
            LocalDate.of(2026, 10, 4), LocalTime.of(11, 0), 2, Occasion.DINNER, null, PHONE, List.of(), List.of());
        assertThatThrownBy(() -> revise(customer, booking.id(), tooSoon))
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.TOO_SOON);
    }

    @Test
    void movingARequestOntoAnotherOpenBookingOfTheSameCustomerIsAConflict() {
        var customer = UUID.randomUUID();
        book(customer, 19, 2);
        var second = book(customer, 20, 2);

        assertThatThrownBy(() -> revise(customer, second.id(), revision(19, 2, null, List.of())))
            .isInstanceOf(ConflictException.class);
        assertThat(asCustomer(customer, () -> service.get(second.id())).startsAt())
            .isEqualTo(Instant.parse("2026-10-10T20:00:00Z"));
    }

    @Test
    void aFailedRevisionKeepsTheOriginalDishes() {
        var customer = UUID.randomUUID();
        var booking = asCustomer(customer, () -> service.request(
            customer, request(19, 4, List.of(new RequestedItem(riz, List.of(regular), 1)))));

        assertThatThrownBy(() -> revise(customer, booking.id(), revision(19, 4, null, List.of(new RequestedItem(riz, List.of(), 1)))))
            .isInstanceOf(BookingRuleViolation.class);

        assertThat(asCustomer(customer, () -> service.get(booking.id())).items()).hasSize(1);
    }

    @Test
    void onlyTheOwnerCanReviseAndOnlyWhileTheBookingIsOpen() {
        var owner = UUID.randomUUID();
        var booking = book(owner, 19, 2);

        assertThatThrownBy(() -> revise(UUID.randomUUID(), booking.id(), revision(20, 2, null, List.of())))
            .isInstanceOf(ResourceNotFoundException.class);

        asCustomer(owner, () -> service.cancel(booking.id(), "Imprévu"));

        assertThatThrownBy(() -> revise(owner, booking.id(), revision(20, 2, null, List.of())))
            .isInstanceOf(ConflictException.class);
    }

    @Test
    void theRestaurantIsToldWhenTheCustomerChangesOrCancelsTheirBooking() {
        var customer = UUID.randomUUID();
        var booking = book(customer, 19, 4);
        revise(customer, booking.id(), revision(20, 6, null, List.of()));
        asCustomer(customer, () -> service.cancel(booking.id(), "Un imprévu"));

        var inbox = new AccountInbox(notifications, business);
        inbox.whenAtLeast(3);
        assertThat(inbox.types()).containsExactlyInAnyOrder(
            NotificationType.NEW_BOOKING_REQUEST, NotificationType.BOOKING_CHANGED_BY_CUSTOMER,
            NotificationType.BOOKING_CANCELLED_BY_CUSTOMER);
        assertThat(inbox.all()).anySatisfy(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.BOOKING_CHANGED_BY_CUSTOMER);
            assertThat(notification.params()).containsEntry("partySize", "6").containsEntry("startsAt", "2026-10-10T20:00:00Z");
        });
    }

    @Test
    void cancellingKeepsTheReasonTheCustomerGave() {
        var customer = UUID.randomUUID();
        var booking = book(customer, 19, 2);

        var cancelled = asCustomer(customer, () -> service.cancel(booking.id(), "Un imprévu"));

        assertThat(cancelled.status()).isEqualTo(BookingStatus.CANCELLED);
        assertThat(asCustomer(customer, () -> service.get(booking.id())).reason()).isEqualTo("Un imprévu");
    }

    @Test
    void whileEditingAnAcceptedBookingItsOwnSeatsAreNotCountedAgainstIt() {
        var customer = UUID.randomUUID();
        var booking = book(customer, 19, 20);
        seed.setBookingStatus(booking.id(), "ACCEPTED");
        seed.bookingCapacity(location, 25);
        var evening = 22;

        var others = slots.slotsFor(location, DAY, 20);
        var mine = asCustomer(customer, () -> slots.slotsFor(location, DAY, 20, booking.id()));

        assertThat(others.get(evening).remainingSeats()).isEqualTo(5);
        assertThat(others.get(evening).available()).isFalse();
        assertThat(mine.get(evening).remainingSeats()).isEqualTo(25);
        assertThat(mine.get(evening).available()).isTrue();
    }

    @Test
    void anotherCustomersBookingCannotBeUsedToChangeTheSeatsShown() {
        var owner = UUID.randomUUID();
        var booking = book(owner, 19, 2);

        assertThatThrownBy(() -> asCustomer(UUID.randomUUID(), () -> slots.slotsFor(location, DAY, 2, booking.id())))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void aDishPreOrderedWithAnImageKeepsTheFirstImage() {
        seed.image(business, riz, "https://img.test/riz-1.png", 0);
        seed.image(business, riz, "https://img.test/riz-2.png", 1);
        var customer = UUID.randomUUID();

        var booking = asCustomer(customer, () -> service.request(
            customer, request(19, 2, List.of(new RequestedItem(riz, List.of(regular), 1)))));

        assertThat(booking.items().get(0).imageUrl()).isEqualTo("https://img.test/riz-1.png");
        assertThat(asCustomer(customer, () -> service.get(booking.id())).items().get(0).imageUrl())
            .isEqualTo("https://img.test/riz-1.png");
    }

    @Test
    void aDishWithoutImagesHasNoImage() {
        var customer = UUID.randomUUID();

        var booking = asCustomer(customer, () -> service.request(
            customer, request(19, 2, List.of(new RequestedItem(riz, List.of(regular), 1)))));

        assertThat(booking.items().get(0).imageUrl()).isNull();
    }

    @Test
    void aCustomerDeletesACancelledDeclinedOrCompletedBooking() {
        var customer = UUID.randomUUID();
        var cancelled = book(customer, 12, 2);
        asCustomer(customer, () -> service.cancel(cancelled.id(), "Imprévu"));
        var declined = seed.booking(customer, business, location, Instant.parse("2026-10-12T19:00:00Z"), 2, "DECLINED");
        var completed = seed.booking(customer, business, location, NOW.minusSeconds(86_400), 2, "ACCEPTED");

        asCustomer(customer, () -> {
            service.delete(cancelled.id());
            service.delete(declined);
            service.delete(completed);
            return null;
        });

        assertThat(asCustomer(customer, () -> service.list(null, PageRequest.of(0, 20, 50))).items()).isEmpty();
        assertThat(asCustomer(customer, () -> service.list(null, PageRequest.of(0, 20, 50))).total()).isZero();
        assertThatThrownBy(() -> asCustomer(customer, () -> service.get(cancelled.id())))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void aBookingStillWaitingOrAcceptedInTheFutureCannotBeDeleted() {
        var customer = UUID.randomUUID();
        var pending = book(customer, 19, 2);
        var accepted = book(customer, 20, 2);
        seed.setBookingStatus(accepted.id(), "ACCEPTED");

        assertThatThrownBy(() -> asCustomer(customer, () -> { service.delete(pending.id()); return null; }))
            .isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> asCustomer(customer, () -> { service.delete(accepted.id()); return null; }))
            .isInstanceOf(ConflictException.class);
        assertThat(asCustomer(customer, () -> service.list(null, PageRequest.of(0, 20, 50))).total()).isEqualTo(2);
    }

    @Test
    void aCustomerCannotDeleteSomeoneElsesBookingOrDeleteTwice() {
        var owner = UUID.randomUUID();
        var booking = book(owner, 19, 2);
        asCustomer(owner, () -> service.cancel(booking.id(), "Imprévu"));

        assertThatThrownBy(() -> asCustomer(UUID.randomUUID(), () -> { service.delete(booking.id()); return null; }))
            .isInstanceOf(ResourceNotFoundException.class);

        asCustomer(owner, () -> { service.delete(booking.id()); return null; });

        assertThatThrownBy(() -> asCustomer(owner, () -> { service.delete(booking.id()); return null; }))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void deletingABookingOnlyHidesItFromTheCustomerAndKeepsItsStatus() {
        var customer = UUID.randomUUID();
        var past = seed.booking(customer, business, location, NOW.minusSeconds(86_400), 5, "ACCEPTED");
        asCustomer(customer, () -> { service.delete(past); return null; });

        assertThat(seed.bookingStatus(past)).isEqualTo("ACCEPTED");
    }
}
