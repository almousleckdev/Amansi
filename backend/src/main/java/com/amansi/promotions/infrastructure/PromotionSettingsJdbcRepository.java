package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.PromotionSettingsRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.UUID;

@Repository
class PromotionSettingsJdbcRepository implements PromotionSettingsRepository {

    private final JdbcTemplate jdbc;

    PromotionSettingsJdbcRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = adminJdbc;
    }

    @Override
    public @Nullable Long lowPriceLimit() {
        return jdbc.queryForObject("select low_price_limit_minor_units from promotions.promotion_settings", Long.class);
    }

    @Override
    public void changeLowPriceLimit(@Nullable Long limit, UUID adminId, Instant now) {
        jdbc.update(
            "update promotions.promotion_settings set low_price_limit_minor_units = ?, updated_by = ?, updated_at = ?",
            limit, adminId, OfferColumns.timestamp(now));
    }
}
