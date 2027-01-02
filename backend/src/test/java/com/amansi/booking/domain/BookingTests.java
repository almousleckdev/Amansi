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
    private static final Duration VISIT = Duration.ofHours(2);
    private static final PhoneNumber PHONE = PhoneNumber.of("+22370000001");

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static BookingItem item(int quantity, long price) {
        return new BookingItem(UUID.randomUUID(), "Poulet braisé", xof(price), quantity, List.of());
    }

    private static Booking request(int partySize, String note, List<BookingItem> items) {
        return Booking.request(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "ACI 2000", "Chez Fatou", STARTS_AT, VISIT,
            partySize, Occasion.BIRTHDAY, note, PHONE, items, List.of(), NOW);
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
        var option = new ChosenOption(UUID.randomUUID(), "Large", xof(500));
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
        assertThatThrownBy(() -> pending().cancelByCustomer(late, "Imprévu"))
            .isInstanceOf(BookingRuleViolation.class)
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.PASSED);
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
    void theCustomerCancelsAPendingOrAnAcceptedBookingAndSaysWhy() {
        var pendingBooking = pending();
        pendingBooking.cancelByCustomer(NOW, "  Un imprévu  ");
        var accepted = pending();
        accepted.accept(NOW);
        accepted.cancelByCustomer(NOW.plusSeconds(5), "Changement de plans");

        assertThat(pendingBooking.status()).isEqualTo(BookingStatus.CANCELLED);
        assertThat(pendingBooking.reason()).isEqualTo("Un imprévu");
        assertThat(accepted.status()).isEqualTo(BookingStatus.CANCELLED);
        assertThat(accepted.reason()).isEqualTo("Changement de plans");
    }

    @Test
    void aCustomerCancellationNeedsAReasonOfAtMostTwoHundredCharacters() {
        assertThatThrownBy(() -> pending().cancelByCustomer(NOW, "  ")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> pending().cancelByCustomer(NOW, "r".repeat(Booking.MAX_REASON_LENGTH + 1)))
            .isInstanceOf(IllegalArgumentException.class);
        var booking = pending();

        booking.cancelByCustomer(NOW, "r".repeat(Booking.MAX_REASON_LENGTH));

        assertThat(booking.status()).isEqualTo(BookingStatus.CANCELLED);
    }

    @Test
    void aDeclinedOrCancelledBookingCannotBeCancelledAgain() {
        var declined = pending();
        declined.decline(NOW, "Complet");
        var cancelled = pending();
        cancelled.cancelByCustomer(NOW, "Imprévu");

        assertThatThrownBy(() -> declined.cancelByCustomer(NOW, "Imprévu")).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> cancelled.cancelByCustomer(NOW, "Imprévu")).isInstanceOf(ConflictException.class);
    }

    private static void revise(Booking booking, Instant now, Instant startsAt, int partySize, String note, List<BookingItem> items) {
        booking.revise(
            now, startsAt, VISIT, partySize, Occasion.ANNIVERSARY, note, PhoneNumber.of("+22370000002"), items, List.of());
    }

    @Test
    void revisingReplacesTheDetailsAndKeepsTheIdentity() {
        var booking = request(4, "Un gâteau", List.of(item(1, 4500)));
        var newStart = Instant.parse("2026-10-11T20:00:00Z");

        revise(booking, NOW.plusSeconds(60), newStart, 6, "  Près de la fenêtre  ", List.of(item(3, 2000)));

        assertThat(booking.startsAt()).isEqualTo(newStart);
        assertThat(booking.partySize()).isEqualTo(6);
        assertThat(booking.occasion()).isEqualTo(Occasion.ANNIVERSARY);
        assertThat(booking.note()).isEqualTo("Près de la fenêtre");
        assertThat(booking.contactPhone()).isEqualTo(PhoneNumber.of("+22370000002"));
        assertThat(booking.items()).singleElement().satisfies(each -> assertThat(each.quantity()).isEqualTo(3));
        assertThat(booking.estimatedTotal()).isEqualTo(xof(6000));
        assertThat(booking.createdAt()).isEqualTo(NOW);
        assertThat(booking.updatedAt()).isEqualTo(NOW.plusSeconds(60));
    }

    @Test
    void revisingAnAcceptedBookingSendsItBackToTheRestaurantForConfirmation() {
        var booking = pending();
        booking.accept(NOW);

        revise(booking, NOW.plusSeconds(60), STARTS_AT, 4, null, List.of());

        assertThat(booking.status()).isEqualTo(BookingStatus.PENDING);
        assertThat(booking.respondedAt()).isNull();
        assertThat(booking.reason()).isNull();
    }

    @Test
    void revisingAPendingBookingKeepsItPending() {
        var booking = pending();

        revise(booking, NOW.plusSeconds(60), STARTS_AT, 5, null, List.of());

        assertThat(booking.status()).isEqualTo(BookingStatus.PENDING);
    }

    @Test
    void aDeclinedOrCancelledBookingCannotBeRevised() {
        var declined = pending();
        declined.decline(NOW, "Complet");
        var cancelled = pending();
        cancelled.cancelByCustomer(NOW, "Imprévu");

        assertThatThrownBy(() -> revise(declined, NOW, STARTS_AT, 4, null, List.of())).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> revise(cancelled, NOW, STARTS_AT, 4, null, List.of())).isInstanceOf(ConflictException.class);
    }

    @Test
    void aBookingWhoseTimeHasPassedCannotBeRevised() {
        var late = STARTS_AT.plus(Duration.ofMinutes(1));

        assertThatThrownBy(() -> revise(pending(), late, STARTS_AT, 4, null, List.of()))
            .isInstanceOf(BookingRuleViolation.class)
            .extracting(error -> ((BookingRuleViolation) error).reason()).isEqualTo(BookingRuleViolationReason.PASSED);
    }

    @Test
    void aRevisionIsHeldToTheSameLimitsAsARequest() {
        assertThatThrownBy(() -> revise(pending(), NOW, STARTS_AT, 0, null, List.of()))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> revise(pending(), NOW, STARTS_AT, 2, "n".repeat(Booking.MAX_NOTE_LENGTH + 1), List.of()))
            .isInstanceOf(IllegalArgumentException.class);
        var tooMany = java.util.stream.IntStream.range(0, Booking.MAX_ITEMS + 1).mapToObj(i -> item(1, 1000)).toList();
        assertThatThrownBy(() -> revise(pending(), NOW, STARTS_AT, 2, null, tooMany))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aRejectedRevisionLeavesTheBookingUntouched() {
        var booking = request(4, "Un gâteau", List.of(item(1, 4500)));

        assertThatThrownBy(() -> revise(booking, NOW, Instant.parse("2026-10-11T20:00:00Z"), 0, "Autre", List.of()))
            .isInstanceOf(IllegalArgumentException.class);

        assertThat(booking.partySize()).isEqualTo(4);
        assertThat(booking.startsAt()).isEqualTo(STARTS_AT);
        assertThat(booking.note()).isEqualTo("Un gâteau");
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
    void aBookingEndsWhenItsVisitIsOver() {
        assertThat(pending().endsAt()).isEqualTo(Instant.parse("2026-10-10T21:00:00Z"));
    }

    @Test
    void aVisitLastsOneToFourHours() {
        assertThatThrownBy(() -> requestLasting(Duration.ofMinutes(59))).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> requestLasting(Duration.ofMinutes(241))).isInstanceOf(IllegalArgumentException.class);
        assertThat(requestLasting(Duration.ofHours(1)).visit()).isEqualTo(Duration.ofHours(1));
        assertThat(requestLasting(Duration.ofHours(4)).visit()).isEqualTo(Duration.ofHours(4));
    }

    private static Booking requestLasting(Duration visit) {
        return Booking.request(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "ACI 2000", "Chez Fatou", STARTS_AT, visit, 4,
            Occasion.DINNER, null, PHONE, List.of(), List.of(), NOW);
    }

    @Test
    void onlyPendingAndAcceptedBookingsAreOpen() {
        assertThat(BookingStatus.PENDING.isOpen()).isTrue();
        assertThat(BookingStatus.ACCEPTED.isOpen()).isTrue();
        assertThat(BookingStatus.DECLINED.isOpen()).isFalse();
        assertThat(BookingStatus.CANCELLED.isOpen()).isFalse();
    }

    @Test
    void aBookingIsFinishedOnceItIsDeclinedCancelledOrItsTimeHasPassed() {
        var declined = pending();
        declined.decline(NOW, "Complet");
        var cancelled = pending();
        cancelled.cancelByCustomer(NOW, "Imprévu");
        var late = STARTS_AT.plus(Duration.ofMinutes(1));

        assertThat(declined.isFinished(NOW)).isTrue();
        assertThat(cancelled.isFinished(NOW)).isTrue();
        assertThat(pending().isFinished(late)).isTrue();
        assertThat(pending().isFinished(NOW)).isFalse();
    }

    @Test
    void aFinishedBookingCanBeHiddenFromTheCustomerWithoutChangingItsStatus() {
        var accepted = pending();
        accepted.accept(NOW);
        var late = STARTS_AT.plus(Duration.ofHours(3));

        accepted.hideFromCustomer(late);

        assertThat(accepted.hiddenByCustomer()).isTrue();
        assertThat(accepted.status()).isEqualTo(BookingStatus.ACCEPTED);
        assertThat(pending().hiddenByCustomer()).isFalse();
    }

    @Test
    void aBookingThatIsStillOpenCannotBeHidden() {
        var accepted = pending();
        accepted.accept(NOW);

        assertThatThrownBy(() -> pending().hideFromCustomer(NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> accepted.hideFromCustomer(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void aDishKeepsTheImageItWasBookedWith() {
        var withImage = new BookingItem(UUID.randomUUID(), "Poulet", xof(2000), 1, List.of(), "https://img/p.png");

        assertThat(withImage.imageUrl()).isEqualTo("https://img/p.png");
        assertThat(item(1, 1000).imageUrl()).isNull();
    }
}
