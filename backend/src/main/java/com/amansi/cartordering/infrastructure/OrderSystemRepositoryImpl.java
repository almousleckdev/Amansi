package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.cartordering.domain.PaidFood;
import com.amansi.cartordering.domain.PlacedOrderIdentity;
import com.amansi.cartordering.domain.PreparationEstimate;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Repository
class OrderSystemRepositoryImpl implements OrderSystemRepository {

    private final JdbcTemplate adminJdbc;
    private final NamedParameterJdbcTemplate namedAdminJdbc;

    OrderSystemRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.adminJdbc = adminJdbc;
        this.namedAdminJdbc = new NamedParameterJdbcTemplate(adminJdbc);
    }

    @Override
    public boolean markPaid(UUID orderId, Instant now) {
        return adminJdbc.update("""
            update cartordering.orders set status = 'PLACED', paid_at = ?, updated_at = ?
            where id = ? and status = 'PENDING_PAYMENT'
            """, Timestamp.from(now), Timestamp.from(now), orderId) == 1;
    }

    @Override
    public boolean markDelivered(UUID orderId, Instant now) {
        return adminJdbc.update("""
            update cartordering.orders set status = 'DELIVERED', delivered_at = ?, updated_at = ?
            where id = ? and status = 'READY_FOR_PICKUP'
            """, Timestamp.from(now), Timestamp.from(now), orderId) == 1;
    }

    @Override
    public Optional<OrderStatus> statusOf(UUID orderId) {
        return adminJdbc.query(
                "select status from cartordering.orders where id = ? and kind = 'DELIVERY'",
                (rs, rowNum) -> OrderStatus.valueOf(rs.getString("status")), orderId)
            .stream().findFirst();
    }

    @Override
    public boolean isWaitingForAnswer(UUID orderId) {
        return Boolean.TRUE.equals(adminJdbc.queryForObject(
            "select exists (select 1 from cartordering.orders where id = ? and status = 'PLACED')", Boolean.class, orderId));
    }

    @Override
    public Optional<PlacedOrderIdentity> identityOf(UUID orderId) {
        return adminJdbc.query(
                "select business_id, customer_id, business_display_name, reference from cartordering.orders where id = ? and kind = 'DELIVERY'",
                (rs, rowNum) -> new PlacedOrderIdentity(
                    (UUID) rs.getObject("business_id"), (UUID) rs.getObject("customer_id"),
                    rs.getString("business_display_name"), rs.getString("reference")), orderId)
            .stream().findFirst();
    }

    @Override
    public Optional<PaidFood> paidFoodOf(UUID orderId) {
        return adminJdbc.query(
                """
                select o.business_id, o.customer_id, o.location_id, o.business_display_name, o.delivered_at,
                    o.subtotal_minor_units - coalesce((
                        select sum(d.amount_minor_units) from cartordering.order_discount d
                        where d.order_id = o.id and d.target = 'FOOD'), 0) as paid
                from cartordering.orders o
                where o.id = ? and o.kind = 'DELIVERY' and o.status = 'DELIVERED' and o.delivered_at is not null
                """,
                (rs, rowNum) -> new PaidFood(
                    rs.getObject("business_id", UUID.class), rs.getObject("customer_id", UUID.class),
                    rs.getObject("location_id", UUID.class), rs.getString("business_display_name"), rs.getLong("paid"),
                    rs.getTimestamp("delivered_at").toInstant()), orderId)
            .stream().findFirst();
    }

    @Override
    public Optional<Instant> estimatedReadyAt(UUID orderId) {
        return adminJdbc.query(
                """
                select accepted_at, preparation_minutes from cartordering.orders
                where id = ? and accepted_at is not null and preparation_minutes is not null
                """,
                (rs, rowNum) -> PreparationEstimate.readyAt(
                    rs.getTimestamp("accepted_at").toInstant(), rs.getInt("preparation_minutes")), orderId)
            .stream().findFirst();
    }

    @Override
    public List<UUID> expireUnpaid(Instant placedBefore, Instant now) {
        return adminJdbc.queryForList("""
            update cartordering.orders
            set status = 'CANCELLED', cancelled_at = ?, cancel_reason = 'PAYMENT_EXPIRED', updated_at = ?
            where status = 'PENDING_PAYMENT' and placed_at < ?
            returning id
            """, UUID.class, Timestamp.from(now), Timestamp.from(now), Timestamp.from(placedBefore));
    }

    @Override
    public List<UUID> expireUnansweredPaid(Instant paidBefore, Instant now) {
        return adminJdbc.queryForList("""
            update cartordering.orders
            set status = 'CANCELLED', cancelled_at = ?, cancel_reason = 'VENDOR_NO_RESPONSE', updated_at = ?
            where kind = 'DELIVERY' and status = 'PLACED' and paid_at < ?
            returning id
            """, UUID.class, Timestamp.from(now), Timestamp.from(now), Timestamp.from(paidBefore));
    }

    @Override
    public Map<UUID, Instant> waitingSince(Set<UUID> orderIds) {
        if (orderIds.isEmpty()) {
            return Map.of();
        }
        return namedAdminJdbc.query(
                "select id, coalesce(paid_at, placed_at) as waiting_since from cartordering.orders where status = 'PLACED' and id in (:ids)",
                new MapSqlParameterSource("ids", orderIds),
                (rs, rowNum) -> Map.entry(rs.getObject("id", UUID.class), rs.getTimestamp("waiting_since").toInstant()))
            .stream().collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
    }

    @Override
    public Set<UUID> closedWithoutFulfilmentAmong(Set<UUID> orderIds) {
        if (orderIds.isEmpty()) {
            return Set.of();
        }
        return new HashSet<>(namedAdminJdbc.queryForList(
            "select id from cartordering.orders where status in ('CANCELLED', 'REJECTED') and id in (:ids)",
            new MapSqlParameterSource("ids", orderIds), UUID.class));
    }
}
