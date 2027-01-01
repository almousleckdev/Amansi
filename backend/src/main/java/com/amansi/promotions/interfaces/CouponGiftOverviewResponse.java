package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.CouponGiftOverview;

import java.util.List;

public record CouponGiftOverviewResponse(
    String month, long monthlyBudget, long committed, long left, long couponsGiven, long couponsUsed, long amountUsed,
    List<GiftRuleResponse> rules) {

    static CouponGiftOverviewResponse from(CouponGiftOverview overview) {
        var usage = overview.usage();
        return new CouponGiftOverviewResponse(
            overview.month().toString(), overview.budget().total(), overview.budget().committed(), overview.budget().left(),
            usage.given(), usage.used(), usage.amountUsed(), overview.rules().stream().map(GiftRuleResponse::from).toList());
    }
}
