package com.amansi.promotions.domain;

import org.junit.jupiter.api.Test;

import java.time.ZoneOffset;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static com.amansi.promotions.domain.Offers.ADMIN;
import static com.amansi.promotions.domain.Offers.BUSINESS;
import static com.amansi.promotions.domain.Offers.LOCATION;
import static com.amansi.promotions.domain.Offers.NOW;
import static com.amansi.promotions.domain.Offers.OPEN;
import static com.amansi.promotions.domain.Offers.fixed;
import static com.amansi.promotions.domain.Offers.platformPromotion;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PersonalCouponPricingTests {

    private static final Map<UUID, OfferUsage> NO_USAGE = Map.of();
    private static final UUID HOLDER = UUID.randomUUID();

    private static Coupon referralCoupon(String code, long amount) {
        var details = new CouponDetails(
            code, null, "Referral reward", fixed(DiscountTarget.FOOD, amount), Funding.platform(), OPEN, 1, 1, false);
        return Coupon.issueForReferral(HOLDER, UUID.randomUUID(), ADMIN, details, NOW);
    }

    private static PricingContext orderBy(UUID customer, String... codes) {
        return new PricingContext(customer, false, BUSINESS, LOCATION, List.of(Offers.dish(10_000)), 1_140, 1_500, List.of(codes), NOW, ZoneOffset.UTC);
    }

    private static PricedOrder price(PricingContext context, List<Promotion> promotions, Coupon coupon, OfferUsage usage) {
        return PricingEngine.price(context, promotions, NO_USAGE, Map.of(coupon.code(), coupon), Map.of(coupon.id(), usage));
    }

    @Test
    void aReferralCouponIsActiveAtOnceOwnedByItsHolderAndNeverListed() {
        var coupon = referralCoupon("REFAAAA1", 1_000);

        assertThat(coupon.source()).isEqualTo(CouponSource.REFERRAL);
        assertThat(coupon.status()).isEqualTo(OfferStatus.ACTIVE);
        assertThat(coupon.owner()).isEqualTo(PromotionOwner.PLATFORM);
        assertThat(coupon.holderCustomerId()).isEqualTo(HOLDER);
        assertThat(coupon.referralId()).isNotNull();
        assertThat(coupon.listed()).isFalse();
        assertThat(coupon.isPersonal()).isTrue();
    }

    @Test
    void theHolderGetsTheDiscount() {
        var coupon = referralCoupon("REFAAAA2", 1_000);

        var priced = price(orderBy(HOLDER, "REFAAAA2"), List.of(), coupon, OfferUsage.NONE);

        assertThat(priced.totalDiscount()).isEqualTo(1_000);
        assertThat(priced.platformFunded()).isEqualTo(1_000);
        assertThat(priced.vendorFunded()).isZero();
        assertThat(priced.rejectedCodes()).isEmpty();
    }

    @Test
    void anotherCustomerIsToldTheCodeIsUnknownSoItsExistenceIsNotRevealed() {
        var coupon = referralCoupon("REFAAAA3", 1_000);

        var priced = price(orderBy(UUID.randomUUID(), "REFAAAA3"), List.of(), coupon, OfferUsage.NONE);

        assertThat(priced.discounts()).isEmpty();
        assertThat(priced.rejectedCodes()).containsExactly(new RejectedCode("REFAAAA3", CouponRejection.UNKNOWN_CODE));
    }

    @Test
    void aReferralCouponWorksOnlyOnce() {
        var coupon = referralCoupon("REFAAAA4", 1_000);

        var again = price(orderBy(HOLDER, "REFAAAA4"), List.of(), coupon, new OfferUsage(1, 1, 1_000));

        assertThat(again.discounts()).isEmpty();
        assertThat(again.rejectedCodes()).containsExactly(new RejectedCode("REFAAAA4", CouponRejection.USAGE_LIMIT_REACHED));
    }

    @Test
    void anExpiredReferralCouponIsRefused() {
        var coupon = referralCoupon("REFAAAA5", 1_000);
        var later = new PricingContext(HOLDER, false, BUSINESS, LOCATION, List.of(Offers.dish(10_000)), 0, 0, List.of("REFAAAA5"), NOW.plus(Duration.ofDays(1)), ZoneOffset.UTC);

        var priced = price(later, List.of(), coupon, OfferUsage.NONE);

        assertThat(priced.rejectedCodes()).containsExactly(new RejectedCode("REFAAAA5", CouponRejection.EXPIRED));
    }

    @Test
    void aReferralCouponAndAPromotionAreNotCombinedTheBiggerSavingWins() {
        var smallPromotion = platformPromotion(fixed(DiscountTarget.FOOD, 500));
        var bigCoupon = referralCoupon("REFAAAA6", 1_500);

        var couponWins = price(orderBy(HOLDER, "REFAAAA6"), List.of(smallPromotion), bigCoupon, OfferUsage.NONE);

        assertThat(couponWins.discounts()).singleElement().satisfies(discount -> {
            assertThat(discount.source()).isEqualTo(DiscountSource.COUPON);
            assertThat(discount.amount()).isEqualTo(1_500);
        });
        assertThat(couponWins.rejectedCodes()).isEmpty();

        var bigPromotion = platformPromotion(fixed(DiscountTarget.FOOD, 2_000));
        var smallCoupon = referralCoupon("REFAAAA7", 800);

        var promotionWins = price(orderBy(HOLDER, "REFAAAA7"), List.of(bigPromotion), smallCoupon, OfferUsage.NONE);

        assertThat(promotionWins.discounts()).singleElement().satisfies(discount -> {
            assertThat(discount.source()).isEqualTo(DiscountSource.PROMOTION);
            assertThat(discount.amount()).isEqualTo(2_000);
        });
        assertThat(promotionWins.rejectedCodes()).containsExactly(new RejectedCode("REFAAAA7", CouponRejection.CANNOT_COMBINE));
    }

    @Test
    void aTieKeepsThePromotionAndRefusesTheReferralCoupon() {
        var promotion = platformPromotion(fixed(DiscountTarget.FOOD, 1_000));
        var coupon = referralCoupon("REFAAAA8", 1_000);

        var priced = price(orderBy(HOLDER, "REFAAAA8"), List.of(promotion), coupon, OfferUsage.NONE);

        assertThat(priced.discounts()).singleElement().satisfies(discount -> assertThat(discount.source()).isEqualTo(DiscountSource.PROMOTION));
        assertThat(priced.rejectedCodes()).containsExactly(new RejectedCode("REFAAAA8", CouponRejection.CANNOT_COMBINE));
    }

    @Test
    void anOrdinaryCouponStillCombinesWithAPromotion() {
        var promotion = platformPromotion(fixed(DiscountTarget.FOOD, 500));
        var ordinary = Offers.platformCoupon("PLAIN1000", fixed(DiscountTarget.FOOD, 1_000));

        var priced = price(orderBy(UUID.randomUUID(), "PLAIN1000"), List.of(promotion), ordinary, OfferUsage.NONE);

        assertThat(priced.discounts()).hasSize(2);
        assertThat(priced.totalDiscount()).isEqualTo(1_500);
    }

    @Test
    void aReferralCouponMustBeFundedByAmansi() {
        var details = new CouponDetails(
            "REFAAAA9", null, null, fixed(DiscountTarget.FOOD, 1_000), Funding.vendor(), OPEN, 1, 1, false);

        assertThatThrownBy(() -> Coupon.issueForReferral(HOLDER, UUID.randomUUID(), ADMIN, details, NOW))
            .isInstanceOf(RuntimeException.class);
    }
}
