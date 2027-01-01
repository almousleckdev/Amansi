package com.amansi.cartordering.infrastructure;

import java.time.Instant;
import java.sql.Timestamp;
import java.util.Set;
import com.amansi.cartordering.domain.CustomerOrderFactsReader;
import com.amansi.cartordering.domain.DeliveredOrderFact;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcCustomerOrderFactsReader implements CustomerOrderFactsReader {

    private final JdbcTemplate adminJdbc;

    JdbcCustomerOrderFactsReader(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.adminJdbc = adminJdbc;
    }

    @Override
    public boolean hasAnyOrder(UUID customerId) {
        return exists("select exists (select 1 from cartordering.orders where kind = 'DELIVERY' and customer_id = ?)", customerId);
    }

    @Override
    public boolean hasDeliveredOrder(UUID customerId) {
        return exists(
            "select exists (select 1 from cartordering.orders where kind = 'DELIVERY' and customer_id = ? and status = 'DELIVERED' and paid_at is not null)",
            customerId);
    }

    @Override
    public boolean hasPaidOrderInProgress(UUID customerId) {
        return exists("""
            select exists (
                select 1 from cartordering.orders
                where kind = 'DELIVERY' and customer_id = ? and paid_at is not null
                and status in ('PLACED', 'ACCEPTED', 'PREPARING', 'READY_FOR_PICKUP'))
            """, customerId);
    }

    @Override
    public Optional<Instant> lastDeliveredAt(UUID customerId) {
        return Optional.ofNullable(adminJdbc.queryForObject(
                "select max(delivered_at) from cartordering.orders where kind = 'DELIVERY' and customer_id = ? and status = 'DELIVERED' and paid_at is not null",
                Timestamp.class, customerId))
            .map(Timestamp::toInstant);
    }

    @Override
    public Set<UUID> businessesDeliveredFrom(UUID customerId) {
        return Set.copyOf(adminJdbc.queryForList(
            "select distinct business_id from cartordering.orders where kind = 'DELIVERY' and customer_id = ? and status = 'DELIVERED'", UUID.class, customerId));
    }

    @Override
    public Optional<DeliveredOrderFact> earliestDelivered(UUID customerId, long minimumFoodSubtotalMinorUnits) {
        return adminJdbc.query("""
            select id, subtotal_minor_units, delivered_at from cartordering.orders
            where kind = 'DELIVERY' and customer_id = ? and status = 'DELIVERED' and paid_at is not null and delivered_at is not null
            and subtotal_minor_units >= ?
            order by delivered_at, id limit 1
            """,
            (rs, rowNum) -> new DeliveredOrderFact(
                rs.getObject("id", UUID.class), rs.getLong("subtotal_minor_units"), rs.getTimestamp("delivered_at").toInstant()),
            customerId, minimumFoodSubtotalMinorUnits).stream().findFirst();
    }

    private boolean exists(String sql, UUID customerId) {
        return Boolean.TRUE.equals(adminJdbc.queryForObject(sql, Boolean.class, customerId));
    }
}
