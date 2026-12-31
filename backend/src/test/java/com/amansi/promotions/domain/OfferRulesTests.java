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

    private static final ApprovalPolicy POLICY = new ApprovalPolicy(3_000, 5_000, true);

    private static Promotion vendorDraft(DiscountTerms terms, Integer perCustomerLimit) {
        var details = new PromotionDetails(null, "Offer", null, PromotionScope.BUSINESS, List.of(), PromotionAudience.EVERYONE, terms, Funding.vendor(), perCustomerLimit, null, null, Offers.OPEN, 0);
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
    void aSmallRestaurantOfferIsLiveAtOnceAndABigOneWaitsForApproval() {
        var small = vendorDraft(percent(DiscountTarget.FOOD, 2_000), 1);
        var bigPercent = vendorDraft(percent(DiscountTarget.FOOD, 3_001), 1);
        var bigFixed = vendorDraft(fixed(DiscountTarget.FOOD, 5_001), 1);
        var unlimited = vendorDraft(percent(DiscountTarget.FOOD, 1_000), null);

        for (var promotion : List.of(small, bigPercent, bigFixed, unlimited)) {
            promotion.submit(POLICY, NOW);
        }

        assertThat(small.status()).isEqualTo(OfferStatus.ACTIVE);
        assertThat(bigPercent.status()).isEqualTo(OfferStatus.PENDING_APPROVAL);
        assertThat(bigFixed.status()).isEqualTo(OfferStatus.PENDING_APPROVAL);
        assertThat(unlimited.status()).isEqualTo(OfferStatus.PENDING_APPROVAL);
    }

    @Test
    void anAdminApprovesOrRefusesWithAReasonAndTheOwnerCanResubmit() {
        var promotion = vendorDraft(percent(DiscountTarget.FOOD, 5_000), 1);
        promotion.submit(POLICY, NOW);

        assertThatThrownBy(() -> promotion.reject("  ", NOW)).isInstanceOf(IllegalArgumentException.class);
        promotion.reject("Too generous", NOW);
        assertThat(promotion.status()).isEqualTo(OfferStatus.REJECTED);
        assertThat(promotion.lifecycle().rejectionReason()).isEqualTo("Too generous");

        promotion.revise(new PromotionDetails(null, "Offer", null, PromotionScope.BUSINESS, List.of(), PromotionAudience.EVERYONE, percent(DiscountTarget.FOOD, 2_000), Funding.vendor(), 1, null, null, Offers.OPEN, 0), NOW);
        promotion.submit(POLICY, NOW);
        assertThat(promotion.status()).isEqualTo(OfferStatus.ACTIVE);
    }

    @Test
    void aLiveOfferCannotBeEditedUntilPaused() {
        var promotion = vendorDraft(percent(DiscountTarget.FOOD, 1_000), 1);
        promotion.submit(POLICY, NOW);
        var change = Offers.details(percent(DiscountTarget.FOOD, 500), Funding.vendor(), PromotionScope.BUSINESS, List.of());

        assertThatThrownBy(() -> promotion.revise(change, NOW)).isInstanceOf(ConflictException.class);
        promotion.pause(PromotionOwner.VENDOR, NOW);
        promotion.revise(change, NOW);
        assertThat(promotion.terms().value()).isEqualTo(500);
    }

    private static PromotionDetails vendorDetails(DiscountTerms terms, Integer perCustomerLimit, OfferWindow window) {
        return new PromotionDetails(null, "Offer", null, PromotionScope.BUSINESS, List.of(), PromotionAudience.EVERYONE, terms, Funding.vendor(), perCustomerLimit, null, null, window, 0);
    }

    private static Promotion approvedAndPaused(DiscountTerms terms) {
        var promotion = vendorDraft(terms, 1);
        promotion.submit(POLICY, NOW);
        promotion.approve(ADMIN, NOW);
        promotion.pause(PromotionOwner.VENDOR, NOW);
        return promotion;
    }

    @Test
    void anApprovedOfferSavedWithoutAChangeIsResumedAtOnce() {
        var terms = percent(DiscountTarget.FOOD, 5_000);
        var promotion = approvedAndPaused(terms);

        promotion.revise(vendorDetails(terms, 1, Offers.OPEN), NOW);
        promotion.resume(PromotionOwner.VENDOR, POLICY, NOW);

        assertThat(promotion.status()).isEqualTo(OfferStatus.ACTIVE);
    }

    @Test
    void anyChangeToAnApprovedOfferAboveTheLimitsIsReviewedAgain() {
        var terms = percent(DiscountTarget.FOOD, 5_000);
        var longer = new OfferWindow(NOW.minusSeconds(3600), NOW.plusSeconds(360_000));
        for (var change : List.of(
                vendorDetails(percent(DiscountTarget.FOOD, 9_000), 1, Offers.OPEN), vendorDetails(terms, null, Offers.OPEN),
                vendorDetails(terms, 1, longer))) {
            var promotion = approvedAndPaused(terms);

            promotion.revise(change, NOW);
            promotion.resume(PromotionOwner.VENDOR, POLICY, NOW);

            assertThat(promotion.status()).isEqualTo(OfferStatus.PENDING_APPROVAL);
        }
    }

    @Test
    void anOfferLoweredUnderTheLimitsIsResumedAtOnce() {
        var promotion = approvedAndPaused(percent(DiscountTarget.FOOD, 5_000));

        promotion.revise(vendorDetails(percent(DiscountTarget.FOOD, 2_000), 1, Offers.OPEN), NOW);
        promotion.resume(PromotionOwner.VENDOR, POLICY, NOW);

        assertThat(promotion.status()).isEqualTo(OfferStatus.ACTIVE);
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
    void anOfferFromAmansiIsResumedWithoutApproval() {
        var promotion = Offers.platformPromotion(percent(DiscountTarget.FOOD, 9_000));
        promotion.pause(PromotionOwner.PLATFORM, NOW);

        promotion.resume(PromotionOwner.PLATFORM, POLICY, NOW);

        assertThat(promotion.status()).isEqualTo(OfferStatus.ACTIVE);
    }

    @Test
    void transitionsOutOfOrderAreRefused() {
        var promotion = vendorDraft(percent(DiscountTarget.FOOD, 1_000), 1);

        assertThatThrownBy(() -> promotion.pause(PromotionOwner.VENDOR, NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> promotion.approve(ADMIN, NOW)).isInstanceOf(ConflictException.class);
        promotion.end(NOW);
        assertThatThrownBy(() -> promotion.end(NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> promotion.submit(POLICY, NOW)).isInstanceOf(ConflictException.class);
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
