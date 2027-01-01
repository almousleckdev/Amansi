package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.GiftReason;
import com.amansi.promotions.domain.GiftRule;
import com.amansi.promotions.domain.GiftSettingsRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Objects;
import java.util.UUID;

@Repository
class GiftSettingsJdbcRepository implements GiftSettingsRepository {

    private final JdbcTemplate jdbc;

    GiftSettingsJdbcRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = adminJdbc;
    }

    @Override
    public long monthlyBudget() {
        return Objects.requireNonNull(
            jdbc.queryForObject("select monthly_coupon_budget_minor_units from promotions.promotion_settings", Long.class));
    }

    @Override
    public void changeMonthlyBudget(long budget, UUID adminId, Instant now) {
        jdbc.update(
            "update promotions.promotion_settings set monthly_coupon_budget_minor_units = ?, updated_by = ?, updated_at = ?",
            budget, adminId, OfferColumns.timestamp(now));
    }

    @Override
    public List<GiftRule> rules() {
        return jdbc.query(
            "select * from promotions.coupon_gift_rule order by reason desc",
            (rs, rowNum) -> new GiftRule(
                GiftReason.valueOf(rs.getString("reason")), rs.getBoolean("enabled"),
                OfferColumns.giftTermsOf(rs, "amount_minor_units", "minimum_order_minor_units"), OfferColumns.intOrNull(rs, "valid_days")));
    }

    @Override
    public void changeRule(GiftRule rule, UUID adminId, Instant now) {
        var terms = rule.terms();
        jdbc.update("""
            update promotions.coupon_gift_rule
            set enabled = ?, amount_minor_units = ?, minimum_order_minor_units = ?, valid_days = ?, updated_by = ?, updated_at = ?
            where reason = ?
            """, rule.enabled(), terms == null ? null : terms.amount(), terms == null ? null : terms.minimumOrder(), rule.validDays(),
            adminId, OfferColumns.timestamp(now), rule.reason().name());
    }
}
