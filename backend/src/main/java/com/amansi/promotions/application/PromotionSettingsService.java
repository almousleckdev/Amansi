package com.amansi.promotions.application;

import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.promotions.domain.PromotionSettingsRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;

@Service
public class PromotionSettingsService {

    private static final String RESOURCE = "PromotionSettings";

    private final PromotionSettingsRepository settings;
    private final AdminActionAuditor auditor;
    private final Clock clock;

    public PromotionSettingsService(PromotionSettingsRepository settings, AdminActionAuditor auditor, Clock clock) {
        this.settings = settings;
        this.auditor = auditor;
        this.clock = clock;
    }

    @RequiresPermission(Permission.PROMOTION_READ)
    public @Nullable Long lowPriceLimit() {
        return settings.lowPriceLimit();
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public @Nullable Long changeLowPriceLimit(@Nullable Long limit) {
        settings.changeLowPriceLimit(limit, auditor.requireAdminId(), clock.instant());
        auditor.record("PROMOTION_SETTINGS_CHANGED", RESOURCE, "low-price-limit", "low price limit: " + (limit == null ? "none" : limit));
        return limit;
    }
}
