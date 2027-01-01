package com.amansi.promotions.domain;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public interface GiftSettingsRepository {

    long monthlyBudget();

    void changeMonthlyBudget(long budget, UUID adminId, Instant now);

    List<GiftRule> rules();

    void changeRule(GiftRule rule, UUID adminId, Instant now);
}
