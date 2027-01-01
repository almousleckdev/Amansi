package com.amansi.promotions.application;

import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.promotions.domain.BudgetMonth;
import com.amansi.promotions.domain.CouponBudget;
import com.amansi.promotions.domain.CouponGiftRepository;
import com.amansi.promotions.domain.GiftRule;
import com.amansi.promotions.domain.GiftSettingsRepository;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.stereotype.Service;

import java.time.Clock;

@Service
public class CouponGiftSettingsService {

    private static final String RESOURCE = "CouponGift";

    private final GiftSettingsRepository settings;
    private final CouponGiftRepository gifts;
    private final AdminActionAuditor auditor;
    private final Clock clock;

    public CouponGiftSettingsService(
            GiftSettingsRepository settings, CouponGiftRepository gifts, AdminActionAuditor auditor, Clock clock) {
        this.settings = settings;
        this.gifts = gifts;
        this.auditor = auditor;
        this.clock = clock;
    }

    @RequiresPermission(Permission.PROMOTION_READ)
    public CouponGiftOverview overview() {
        return current();
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public CouponGiftOverview changeMonthlyBudget(long budget) {
        var before = settings.monthlyBudget();
        settings.changeMonthlyBudget(budget, auditor.requireAdminId(), clock.instant());
        auditor.record("COUPON_BUDGET_CHANGED", RESOURCE, "monthly-budget", "monthly budget: " + before + " to " + budget);
        return current();
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public CouponGiftOverview changeRule(GiftRule rule) {
        settings.changeRule(rule, auditor.requireAdminId(), clock.instant());
        auditor.record("COUPON_GIFT_RULE_CHANGED", RESOURCE, rule.reason().name(), descriptionOf(rule));
        return current();
    }

    private CouponGiftOverview current() {
        var now = clock.instant();
        var month = BudgetMonth.at(now, BookingLocationQueryService.operatingZone());
        var usage = gifts.usageIn(month, now);
        return new CouponGiftOverview(month.month(), new CouponBudget(settings.monthlyBudget(), usage.committed()), usage, settings.rules());
    }

    private static String descriptionOf(GiftRule rule) {
        var state = rule.enabled() ? "on" : "off";
        var terms = rule.terms();
        return terms == null
            ? state
            : state + ", amount " + terms.amount() + ", minimum order " + terms.minimumOrder() + ", days " + rule.validDays();
    }
}
