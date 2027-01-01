package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.CouponGiftSettingsService;
import com.amansi.promotions.domain.GiftReason;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/admin/coupon-gifts")
public class AdminCouponGiftController {

    private final CouponGiftSettingsService service;

    public AdminCouponGiftController(CouponGiftSettingsService service) {
        this.service = service;
    }

    @GetMapping
    public CouponGiftOverviewResponse overview() {
        return CouponGiftOverviewResponse.from(service.overview());
    }

    @PutMapping("/budget")
    public CouponGiftOverviewResponse changeBudget(@Valid @RequestBody CouponBudgetRequest request) {
        return CouponGiftOverviewResponse.from(service.changeMonthlyBudget(request.monthlyBudget()));
    }

    @PutMapping("/rules/{reason}")
    public CouponGiftOverviewResponse changeRule(@PathVariable GiftReason reason, @Valid @RequestBody GiftRuleRequest request) {
        return CouponGiftOverviewResponse.from(service.changeRule(request.toRule(reason)));
    }
}
