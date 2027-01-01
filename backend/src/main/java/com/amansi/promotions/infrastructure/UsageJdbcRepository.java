package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.AppliedDiscount;
import com.amansi.promotions.domain.DiscountSource;
import com.amansi.promotions.domain.OfferUsage;
import com.amansi.promotions.domain.PromotedOrder;
import com.amansi.promotions.domain.UsageRepository;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Repository
class UsageJdbcRepository implements UsageRepository {

    private static final String RESERVE_PROMOTION = """
        insert into promotions.promotion_application
            (id, promotion_id, customer_id, order_id, status, amount_minor_units, food_subtotal_minor_units, first_at_restaurant, reserved_at)
        values (:id, :offer, :customer, :order, 'RESERVED', :amount, :food, :first, :now)
        """;
    private static final String RESERVE_COUPON = """
        insert into promotions.coupon_redemption (id, coupon_id, customer_id, order_id, status, amount_minor_units, reserved_at)
        values (:id, :offer, :customer, :order, 'RESERVED', :amount, :now)
        """;

    private final NamedParameterJdbcTemplate jdbc;

    UsageJdbcRepository(org.springframework.jdbc.core.JdbcTemplate appJdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(appJdbc);
    }

    @Override
    public Map<UUID, OfferUsage> promotionUsage(Collection<UUID> promotionIds, UUID customerId) {
        return usage("promotion_application", "promotion_id", promotionIds, customerId);
    }

    @Override
    public Map<UUID, OfferUsage> couponUsage(Collection<UUID> couponIds, UUID customerId) {
        return usage("coupon_redemption", "coupon_id", couponIds, customerId);
    }

    private Map<UUID, OfferUsage> usage(String table, String column, Collection<UUID> ids, UUID customerId) {
        var found = new HashMap<UUID, OfferUsage>();
        if (ids.isEmpty()) {
            return found;
        }
        jdbc.query("select " + column + " as offer_id, count(*) as total, count(*) filter (where customer_id = :customer) as mine, "
                + "coalesce(sum(amount_minor_units), 0) as spent from promotions." + table
                + " where " + column + " in (:ids) and status <> 'RELEASED' group by " + column,
            new MapSqlParameterSource().addValue("ids", ids).addValue("customer", customerId),
            rs -> {
                found.put((UUID) rs.getObject("offer_id"), new OfferUsage(rs.getLong("total"), rs.getLong("mine"), rs.getLong("spent")));
            });
        return found;
    }

    @Override
    public void lockOffers(Collection<UUID> offerIds) {
        offerIds.stream().map(UUID::toString).sorted().forEach(id -> jdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended(:id, 0))::text", new MapSqlParameterSource("id", id), String.class));
    }

    @Override
    public void reserve(UUID orderId, UUID customerId, List<AppliedDiscount> discounts, PromotedOrder order, Instant now) {
        for (var discount : discounts) {
            var parameters = new MapSqlParameterSource().addValue("id", UUID.randomUUID()).addValue("offer", discount.sourceId())
                .addValue("customer", customerId).addValue("order", orderId).addValue("amount", discount.amount())
                .addValue("food", order.foodSubtotal()).addValue("first", order.firstAtRestaurant())
                .addValue("now", java.sql.Timestamp.from(now));
            jdbc.update(discount.source() == DiscountSource.PROMOTION ? RESERVE_PROMOTION : RESERVE_COUPON, parameters);
        }
    }

    @Override
    public int consume(UUID orderId, Instant now) {
        return transition(orderId, "CONSUMED", "consumed_at", "RESERVED", now);
    }

    @Override
    public int release(UUID orderId, Instant now) {
        return transition(orderId, "RELEASED", "released_at", "RESERVED", now) + releaseConsumed(orderId, now);
    }

    private int releaseConsumed(UUID orderId, Instant now) {
        return transition(orderId, "RELEASED", "released_at", "CONSUMED", now);
    }

    private int transition(UUID orderId, String to, String stamp, String from, Instant now) {
        var parameters = new MapSqlParameterSource().addValue("order", orderId).addValue("now", java.sql.Timestamp.from(now));
        var updated = 0;
        for (var table : List.of("promotion_application", "coupon_redemption")) {
            updated += jdbc.update("update promotions." + table + " set status = '" + to + "', " + stamp + " = :now"
                + " where order_id = :order and status = '" + from + "'", parameters);
        }
        return updated;
    }
}
