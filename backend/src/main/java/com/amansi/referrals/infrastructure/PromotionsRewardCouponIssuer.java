package com.amansi.referrals.infrastructure;

import com.amansi.promotions.application.IssuedPersonalCoupon;
import com.amansi.promotions.application.PersonalCouponRequest;
import com.amansi.promotions.application.PersonalCouponService;
import com.amansi.promotions.application.PersonalCouponState;
import com.amansi.promotions.application.PersonalCouponView;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.referrals.domain.IssuedReward;
import com.amansi.referrals.domain.RewardCouponIssuer;
import com.amansi.referrals.domain.RewardCouponState;
import com.amansi.referrals.domain.RewardCouponView;
import com.amansi.referrals.domain.RewardKind;
import com.amansi.referrals.domain.RewardSide;
import com.amansi.referrals.domain.RewardTerms;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;

@Component
class PromotionsRewardCouponIssuer implements RewardCouponIssuer {

    private static final String DESCRIPTION = "Referral reward";

    private final PersonalCouponService coupons;

    PromotionsRewardCouponIssuer(PersonalCouponService coupons) {
        this.coupons = coupons;
    }

    @Override
    public IssuedReward issue(UUID beneficiaryCustomerId, UUID referralId, RewardSide side, RewardTerms terms) {
        IssuedPersonalCoupon issued = coupons.issue(new PersonalCouponRequest(
            beneficiaryCustomerId, referralId, DESCRIPTION, kindOf(terms.kind()), terms.value(), terms.maxDiscountMinorUnits(),
            terms.minimumOrderMinorUnits(), terms.validDays()));
        return new IssuedReward(issued.couponId(), issued.code(), issued.validUntil());
    }

    @Override
    public Map<UUID, RewardCouponView> viewsOf(Collection<UUID> couponIds) {
        var views = new LinkedHashMap<UUID, RewardCouponView>();
        coupons.viewsOf(couponIds).forEach(view -> views.put(view.couponId(), viewOf(view)));
        return views;
    }

    private static RewardCouponView viewOf(PersonalCouponView view) {
        return new RewardCouponView(
            view.couponId(), view.code(), view.kind() == DiscountKind.PERCENTAGE ? RewardKind.PERCENTAGE : RewardKind.FIXED,
            view.value(), view.maxDiscountMinorUnits(), view.minimumOrderMinorUnits(), view.validUntil(), stateOf(view.state()));
    }

    private static RewardCouponState stateOf(PersonalCouponState state) {
        return switch (state) {
            case AVAILABLE -> RewardCouponState.AVAILABLE;
            case USED -> RewardCouponState.USED;
            case EXPIRED -> RewardCouponState.EXPIRED;
        };
    }

    private static DiscountKind kindOf(RewardKind kind) {
        return kind == RewardKind.PERCENTAGE ? DiscountKind.PERCENTAGE : DiscountKind.FIXED;
    }
}
