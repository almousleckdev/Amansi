package com.amansi.promotions.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.UUID;

import static com.amansi.promotions.domain.Offers.ADMIN;
import static com.amansi.promotions.domain.Offers.BUSINESS;
import static com.amansi.promotions.domain.Offers.NOW;
import static com.amansi.promotions.domain.Offers.fixed;
import static com.amansi.promotions.domain.Offers.percent;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OfferRulesTests {

    private static Promotion vendorDraft(DiscountTerms terms, Integer perCustomerLimit) {
        var details = new PromotionDetails(null, "Offer", null, PromotionScope.BUSINESS, List.of(), PromotionAudience.EVERYONE, terms, Funding.vendor(), perCustomerLimit, null, null, Offers.OPEN, 0, PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
        return Promotion.create(PromotionOwner.VENDOR, BUSINESS, ADMIN, details, NOW);
    }

    @Test
    void aRestaurantCannotMakeAmansiPayOrDiscountDeliveryOrFees() {
        var platformFunded = Offers.details(fixed(DiscountTarget.FOOD, 100), Funding.platform(), PromotionScope.BUSINESS, List.of());
        var delivery = Offers.details(fixed(DiscountTarget.DELIVERY_FEE, 100), Funding.vendor(), PromotionScope.BUSINESS, List.of());

        assertThatThrownBy(() -> Promotion.create(PromotionOwner.VENDOR, BUSINESS, ADMIN, platformFunded, NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> Promotion.create(PromotionOwner.VENDOR, BUSINESS, ADMIN, delivery, NOW)).isInstanceOf(DomainException.class);
    }

    @Test
    void aRestaurantCannotMakeAnOfferForEveryRestaurant() {
        var everywhere = Offers.details(fixed(DiscountTarget.FOOD, 100), Funding.vendor(), PromotionScope.PLATFORM_WIDE, List.of());

        assertThatThrownBy(() -> Promotion.create(PromotionOwner.VENDOR, BUSINESS, ADMIN, everywhere, NOW)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void anOfferFromAmansiThatChargesARestaurantNeedsConsentThatDoesNotExistYet() {
        var charged = Offers.details(fixed(DiscountTarget.FOOD, 100), Funding.vendor(), PromotionScope.PLATFORM_WIDE, List.of());

        assertThatThrownBy(() -> Promotion.create(PromotionOwner.PLATFORM, null, ADMIN, charged, NOW)).isInstanceOf(DomainException.class);
    }

    @Test
    void aLocationOfferNeedsLocationsAndOnlyThen() {
        var none = Offers.details(fixed(DiscountTarget.FOOD, 100), Funding.vendor(), PromotionScope.LOCATIONS, List.of());
        var surplus = Offers.details(fixed(DiscountTarget.FOOD, 100), Funding.vendor(), PromotionScope.BUSINESS, List.of(UUID.randomUUID()));

        assertThatThrownBy(() -> Promotion.create(PromotionOwner.VENDOR, BUSINESS, ADMIN, none, NOW)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> Promotion.create(PromotionOwner.VENDOR, BUSINESS, ADMIN, surplus, NOW)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aRestaurantOfferIsLiveAsSoonAsItIsPublished() {
        for (var promotion : List.of(
                vendorDraft(percent(DiscountTarget.FOOD, 7_000), 1), vendorDraft(fixed(DiscountTarget.FOOD, 50_000), 1),
                vendorDraft(percent(DiscountTarget.FOOD, 1_000), null))) {
            promotion.submit(NOW);

            assertThat(promotion.status()).isEqualTo(OfferStatus.ACTIVE);
        }
    }

    @Test
    void aRestaurantCannotGiveMoreThanSeventyPercent() {
        var tooMuch = percent(DiscountTarget.FOOD, 7_001);
        var draft = vendorDraft(percent(DiscountTarget.FOOD, 7_000), 1);

        assertThatThrownBy(() -> vendorDraft(tooMuch, 1))
            .isInstanceOfSatisfying(DomainException.class, refused -> assertThat(refused.code()).isEqualTo("DISCOUNT_TOO_HIGH"));
        assertThatThrownBy(() -> draft.revise(vendorDetails(tooMuch, 1, Offers.OPEN), NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> Offers.vendorCoupon("TOOMUCH", tooMuch)).isInstanceOf(DomainException.class);
        assertThat(Offers.platformPromotion(tooMuch).status()).isEqualTo(OfferStatus.ACTIVE);
    }

    @Test
    void anOlderOfferAboveTheLimitCannotBePublishedAgain() {
        var details = vendorDetails(percent(DiscountTarget.FOOD, 9_000), 1, Offers.OPEN);
        for (var status : List.of(OfferStatus.DRAFT, OfferStatus.PAUSED)) {
            var old = Promotion.restore(
                UUID.randomUUID(), PromotionOwner.VENDOR, BUSINESS, ADMIN, NOW,
                OfferLifecycle.restore(status, null, null, null, false, null), details, NOW);

            assertThatThrownBy(() -> {
                if (status == OfferStatus.DRAFT) {
                    old.submit(NOW);
                } else {
                    old.resume(PromotionOwner.VENDOR, NOW);
                }
            }).isInstanceOf(DomainException.class);
            assertThat(old.status()).isEqualTo(status);
        }
    }

    @Test
    void aRefusedOrWaitingOfferFromBeforeCanBePublished() {
        for (var status : List.of(OfferStatus.REJECTED, OfferStatus.PENDING_APPROVAL)) {
            var old = Promotion.restore(
                UUID.randomUUID(), PromotionOwner.VENDOR, BUSINESS, ADMIN, NOW,
                OfferLifecycle.restore(status, null, null, "Too generous", false, null),
                vendorDetails(percent(DiscountTarget.FOOD, 1_000), 1, Offers.OPEN), NOW);

            old.submit(NOW);

            assertThat(old.status()).isEqualTo(OfferStatus.ACTIVE);
            assertThat(old.lifecycle().rejectionReason()).isNull();
        }
    }

    @Test
    void naddinaGivesAReasonToPauseARestaurantOfferAndTheReasonLeavesWithThePause() {
        var promotion = vendorDraft(percent(DiscountTarget.FOOD, 1_000), 1);
        promotion.submit(NOW);

        for (var missing : new String[] {null, "  "}) {
            assertThatThrownBy(() -> promotion.pause(PromotionOwner.PLATFORM, missing, NOW))
                .isInstanceOfSatisfying(DomainException.class, refused -> assertThat(refused.code()).isEqualTo("PAUSE_REASON_REQUIRED"));
        }
        promotion.pause(PromotionOwner.PLATFORM, " Misleading price ", NOW);
        assertThat(promotion.lifecycle().pauseReason()).isEqualTo("Misleading price");
        assertThatThrownBy(() -> promotion.resume(PromotionOwner.VENDOR, NOW)).isInstanceOf(ConflictException.class);

        promotion.resume(PromotionOwner.PLATFORM, NOW);
        assertThat(promotion.lifecycle().pauseReason()).isNull();
    }

    @Test
    void naddinaPausesItsOwnOfferWithoutAReason() {
        var promotion = Offers.platformPromotion(percent(DiscountTarget.FOOD, 9_000));

        promotion.pause(PromotionOwner.PLATFORM, null, NOW);
        promotion.resume(PromotionOwner.PLATFORM, NOW);

        assertThat(promotion.status()).isEqualTo(OfferStatus.ACTIVE);
    }

    @Test
    void onlyARestaurantChoosesDishes() {
        var dishes = Offers.dishDetails(percent(DiscountTarget.FOOD, 1_000), PromotionSelection.dishes(List.of(UUID.randomUUID())), null);
        var platform = new PromotionDetails(
            null, "Offer", null, PromotionScope.PLATFORM_WIDE, List.of(), PromotionAudience.EVERYONE, dishes.terms(), Funding.platform(),
            null, null, null, Offers.OPEN, 0, PromotionOccasion.OTHER, dishes.selection(), null, null);

        assertThat(Offers.with(dishes, PromotionOwner.VENDOR).status()).isEqualTo(OfferStatus.ACTIVE);
        assertThatThrownBy(() -> Offers.with(platform, PromotionOwner.PLATFORM)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void dishesAreChosenOnceEachAndNeverMissing() {
        var dish = UUID.randomUUID();

        assertThat(PromotionSelection.dishes(List.of(dish, dish)).itemIds()).containsExactly(dish);
        assertThatThrownBy(() -> PromotionSelection.dishes(List.of())).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PromotionSelection(SelectionKind.MENU, List.of(dish))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aDishOfferHasNoLargestDiscountPerOrder() {
        var capped = new DiscountTerms(DiscountTarget.FOOD, DiscountKind.PERCENTAGE, 1_000, 500L, null);
        var selection = PromotionSelection.dishes(List.of(UUID.randomUUID()));

        assertThatThrownBy(() -> Offers.dishDetails(capped, selection, null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aLiveOfferCannotBeEditedUntilPaused() {
        var promotion = vendorDraft(percent(DiscountTarget.FOOD, 1_000), 1);
        promotion.submit(NOW);
        var change = Offers.details(percent(DiscountTarget.FOOD, 500), Funding.vendor(), PromotionScope.BUSINESS, List.of());

        assertThatThrownBy(() -> promotion.revise(change, NOW)).isInstanceOf(ConflictException.class);
        promotion.pause(PromotionOwner.VENDOR, null, NOW);
        promotion.revise(change, NOW);
        assertThat(promotion.terms().value()).isEqualTo(500);
    }

    private static PromotionDetails vendorDetails(DiscountTerms terms, Integer perCustomerLimit, OfferWindow window) {
        return new PromotionDetails(null, "Offer", null, PromotionScope.BUSINESS, List.of(), PromotionAudience.EVERYONE, terms, Funding.vendor(), perCustomerLimit, null, null, window, 0, PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
    }

    @Test
    void theSameLocationsInAnotherOrderAreNotAChange() {
        var first = UUID.randomUUID();
        var second = UUID.randomUUID();
        var terms = percent(DiscountTarget.FOOD, 5_000);

        assertThat(Offers.details(terms, Funding.vendor(), PromotionScope.LOCATIONS, List.of(first, second)))
            .isEqualTo(Offers.details(terms, Funding.vendor(), PromotionScope.LOCATIONS, List.of(second, first)));
    }

    @Test
    void transitionsOutOfOrderAreRefused() {
        var promotion = vendorDraft(percent(DiscountTarget.FOOD, 1_000), 1);

        assertThatThrownBy(() -> promotion.pause(PromotionOwner.VENDOR, null, NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> promotion.resume(PromotionOwner.VENDOR, NOW)).isInstanceOf(ConflictException.class);
        promotion.end(NOW);
        assertThatThrownBy(() -> promotion.end(NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> promotion.submit(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void termsRefuseNonsense() {
        assertThatThrownBy(() -> percent(DiscountTarget.FOOD, 10_001)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> fixed(DiscountTarget.FOOD, 0)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DiscountTerms(DiscountTarget.FOOD, DiscountKind.FIXED, 10, -1L, null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new Funding(FundingParty.SPLIT, null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new Funding(FundingParty.PLATFORM, 5_000)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aCodeIsFourToTwentyLettersAndDigitsKeptInCapitals() {
        assertThat(Coupon.normalise("  welcome10 ")).isEqualTo("WELCOME10");
        assertThatThrownBy(() -> Coupon.normalise("ab")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> Coupon.normalise("has space")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> Coupon.normalise("TOO-LONG-CODE-WITH-DASHES")).isInstanceOf(IllegalArgumentException.class);
    }
}
