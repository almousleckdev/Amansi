package com.amansi.booking.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class BookingTests {

    private static final Instant NOW = Instant.parse("2026-10-04T10:00:00Z");
    private static final Instant STARTS_AT = Instant.parse("2026-10-10T19:00:00Z");
    private static final PhoneNumber PHONE = PhoneNumber.of("+22370000001");

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static BookingItem item(int quantity, long price) {
        return new BookingItem(UUID.randomUUID(), "Poulet braisé", xof(price), quantity, List.of());
    }

    private static Booking request(int partySize, String note, List<BookingItem> items) {
        return Booking.request(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "ACI 2000", "Chez Fatou", STARTS_AT, partySize,
            Occasion.BIRTHDAY, note, PHONE, items, NOW);
    }

    private static Booking pending() {
        return request(4, null, List.of());
    }

    @Test
    void aRequestStartsPendingWithItsDetails() {
        var booking = request(4, "  Un gâteau svp  ", List.of(item(2, 4500)));

        assertThat(booking.status()).isEqualTo(BookingStatus.PENDING);
        assertThat(booking.partySize()).isEqualTo(4);
        assertThat(booking.occasion()).isEqualTo(Occasion.BIRTHDAY);
        assertThat(booking.note()).isEqualTo("Un gâteau svp");
        assertThat(booking.contactPhone()).isEqualTo(PHONE);
        assertThat(booking.startsAt()).isEqualTo(STARTS_AT);
        assertThat(booking.locationName()).isEqualTo("ACI 2000");
        assertThat(booking.businessDisplayName()).isEqualTo("Chez Fatou");
        assertThat(booking.respondedAt()).isNull();
        assertThat(booking.reason()).isNull();
        assertThat(booking.createdAt()).isEqualTo(NOW);
    }

    @Test
    void aBlankNoteBecomesNone() {
        assertThat(request(2, "   ", List.of()).note()).isNull();
        assertThat(request(2, null, List.of()).note()).isNull();
    }

    @Test
    void theNoteIsAtMostFiveHundredCharacters() {
        assertThat(request(2, "n".repeat(Booking.MAX_NOTE_LENGTH), List.of()).note()).hasSize(Booking.MAX_NOTE_LENGTH);
        assertThatThrownBy(() -> request(2, "n".repeat(Booking.MAX_NOTE_LENGTH + 1), List.of()))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void thePartyHasAtLeastOneGuest() {
        assertThatThrownBy(() -> request(0, null, List.of())).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aBookingHoldsAtMostTwentyPreOrderedDishes() {
        var tooMany = java.util.stream.IntStream.range(0, Booking.MAX_ITEMS + 1).mapToObj(i -> item(1, 1000)).toList();

        assertThatThrownBy(() -> request(2, null, tooMany)).isInstanceOf(IllegalArgumentException.class);
        assertThat(request(2, null, tooMany.subList(0, Booking.MAX_ITEMS)).items()).hasSize(Booking.MAX_ITEMS);
    }

    @Test
    void aDishQuantityIsBetweenOneAndTwenty() {
        assertThatThrownBy(() -> item(0, 1000)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> item(BookingItem.MAX_QUANTITY + 1, 1000)).isInstanceOf(IllegalArgumentException.class);
        assertThat(item(BookingItem.MAX_QUANTITY, 1000).quantity()).isEqualTo(BookingItem.MAX_QUANTITY);
    }

    @Test
    void theEstimatedTotalAddsEveryDishAtItsOptionPrice() {
        var option = new BookingItem.ChosenOption(UUID.randomUUID(), "Large", xof(500));
        var large = new BookingItem(UUID.randomUUID(), "Burger", xof(2500), 2, List.of(option));

        var booking = request(3, null, List.of(large, item(1, 3000)));

        assertThat(large.unitPrice()).isEqualTo(xof(2500));
        assertThat(large.lineTotal()).isEqualTo(xof(5000));
        assertThat(booking.estimatedTotal()).isEqualTo(xof(8000));
    }

    @Test
    void aBookingWithoutDishesHasAZeroEstimate() {
        assertThat(pending().estimatedTotal()).isEqualTo(xof(0));
    }

    @Test
    void theRestaurantAcceptsAPendingBooking() {
        var booking = pending();

        booking.accept(NOW.plusSeconds(60));

        assertThat(booking.status()).isEqualTo(BookingStatus.ACCEPTED);
        assertThat(booking.respondedAt()).isEqualTo(NOW.plusSeconds(60));
        assertThat(booking.updatedAt()).isEqualTo(NOW.plusSeconds(60));
    }

    @Test
    void aBookingCannotBeAcceptedTwice() {
        var booking = pending();
        booking.accept(NOW);

        assertThatThrownBy(() -> booking.accept(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void aBookingWhoseTimeHasPassedCanNoLongerBeAnswered() {
        var late = STARTS_AT.plus(Duration.ofMinutes(1));

        assertThatThrownBy(() -> pending().accept(late)).isInstanceOf(BookingRuleViolation.class);
        assertThatThrownBy(() -> pending().decline(late, "Complet")).isInstanceOf(BookingRuleViolation.class);
        assertThatThrownBy(() -> pending().cancelByCustomer(late))
            .isInstanceOf(BookingRuleViolation.class)
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolation.Reason.PASSED);
    }

    @Test
    void decliningRecordsTheTrimmedReason() {
        var booking = pending();

        booking.decline(NOW, "  Nous sommes complets  ");

        assertThat(booking.status()).isEqualTo(BookingStatus.DECLINED);
        assertThat(booking.reason()).isEqualTo("Nous sommes complets");
        assertThat(booking.respondedAt()).isEqualTo(NOW);
    }

    @Test
    void aDeclineReasonIsRequiredAndBounded() {
        assertThatThrownBy(() -> pending().decline(NOW, "  ")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> pending().decline(NOW, "r".repeat(Booking.MAX_REASON_LENGTH + 1)))
            .isInstanceOf(IllegalArgumentException.class);
        var booking = pending();
        booking.decline(NOW, "r".repeat(Booking.MAX_REASON_LENGTH));
        assertThat(booking.reason()).hasSize(Booking.MAX_REASON_LENGTH);
    }

    @Test
    void onlyAPendingBookingCanBeDeclined() {
        var accepted = pending();
        accepted.accept(NOW);

        assertThatThrownBy(() -> accepted.decline(NOW, "Complet")).isInstanceOf(ConflictException.class);
    }

    @Test
    void theCustomerCancelsAPendingOrAnAcceptedBooking() {
        var pendingBooking = pending();
        pendingBooking.cancelByCustomer(NOW);
        var accepted = pending();
        accepted.accept(NOW);
        accepted.cancelByCustomer(NOW.plusSeconds(5));

        assertThat(pendingBooking.status()).isEqualTo(BookingStatus.CANCELLED);
        assertThat(accepted.status()).isEqualTo(BookingStatus.CANCELLED);
        assertThat(accepted.reason()).isNull();
    }

    @Test
    void aDeclinedOrCancelledBookingCannotBeCancelledAgain() {
        var declined = pending();
        declined.decline(NOW, "Complet");
        var cancelled = pending();
        cancelled.cancelByCustomer(NOW);

        assertThatThrownBy(() -> declined.cancelByCustomer(NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> cancelled.cancelByCustomer(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void theRestaurantCancelsOnlyAnAcceptedBookingAndMustSayWhy() {
        var accepted = pending();
        accepted.accept(NOW);

        assertThatThrownBy(() -> accepted.cancelByRestaurant(NOW, " ")).isInstanceOf(IllegalArgumentException.class);
        accepted.cancelByRestaurant(NOW, "Fermeture exceptionnelle");

        assertThat(accepted.status()).isEqualTo(BookingStatus.CANCELLED);
        assertThat(accepted.reason()).isEqualTo("Fermeture exceptionnelle");
        assertThatThrownBy(() -> pending().cancelByRestaurant(NOW, "Raison")).isInstanceOf(ConflictException.class);
    }

    @Test
    void theSlotIsTheHourTheBookingStartsIn() {
        assertThat(pending().slot(java.time.ZoneId.of("Africa/Bamako")).start()).isEqualTo(STARTS_AT);
    }

    @Test
    void onlyPendingAndAcceptedBookingsAreOpen() {
        assertThat(BookingStatus.PENDING.isOpen()).isTrue();
        assertThat(BookingStatus.ACCEPTED.isOpen()).isTrue();
        assertThat(BookingStatus.DECLINED.isOpen()).isFalse();
        assertThat(BookingStatus.CANCELLED.isOpen()).isFalse();
    }
}
