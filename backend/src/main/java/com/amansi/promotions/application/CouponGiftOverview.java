package com.amansi.promotions.application;

import com.amansi.promotions.domain.CouponBudget;
import com.amansi.promotions.domain.GiftRule;
import com.amansi.promotions.domain.GiftUsage;

import java.time.YearMonth;
import java.util.List;

public record CouponGiftOverview(YearMonth month, CouponBudget budget, GiftUsage usage, List<GiftRule> rules) {
}
