package com.amansi.loyalty.infrastructure;

import com.amansi.loyalty.domain.GiftDish;
import com.amansi.loyalty.domain.LoyaltyCard;
import com.amansi.loyalty.domain.LoyaltyGift;
import com.amansi.loyalty.domain.LoyaltyProgramme;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;

final class LoyaltyRows {

    static final String CARD_COLUMNS = """
        c.*, (select count(*) from loyalty.stamp s where s.card_id = c.id and s.taken_back_at is null) as visits
        """;

    private LoyaltyRows() {
    }

    static LoyaltyProgramme programme(ResultSet rs, int row) throws SQLException {
        var stoppedAt = rs.getTimestamp("stopped_at");
        return new LoyaltyProgramme(
            rs.getObject("business_id", UUID.class), rs.getBoolean("active"), rs.getInt("visits_needed"), minimum(rs),
            dish(rs), stoppedAt == null ? null : stoppedAt.toInstant());
    }

    static LoyaltyCard card(ResultSet rs, int row) throws SQLException {
        return new LoyaltyCard(
            rs.getObject("id", UUID.class), rs.getObject("business_id", UUID.class),
            rs.getObject("customer_id", UUID.class), rs.getObject("location_id", UUID.class),
            rs.getString("business_display_name"), rs.getInt("visits_needed"), dish(rs), rs.getInt("visits"));
    }

    static LoyaltyGift gift(ResultSet rs, int row) throws SQLException {
        return new LoyaltyGift(
            rs.getObject("id", UUID.class), rs.getObject("card_id", UUID.class), rs.getObject("business_id", UUID.class),
            rs.getObject("customer_id", UUID.class), rs.getObject("location_id", UUID.class),
            rs.getString("business_display_name"), dish(rs), rs.getTimestamp("expires_at").toInstant());
    }

    static Money minimum(ResultSet rs) throws SQLException {
        return Money.of(rs.getLong("minimum_minor_units"), CurrencyCode.valueOf(rs.getString("currency")));
    }

    private static GiftDish dish(ResultSet rs) throws SQLException {
        return new GiftDish(rs.getObject("product_id", UUID.class), rs.getString("product_name"));
    }
}
