package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.PlacedTableOrder;
import com.amansi.cartordering.domain.TableOrderSystemRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.support.TransactionTemplate;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class TableOrderSystemRepositoryImpl implements TableOrderSystemRepository {

    private static final String WITHOUT_ORDERS = """
        closed_at is null and not exists (
            select 1 from cartordering.orders o
            where o.visit_id = table_visit.id and o.status not in ('REJECTED', 'CANCELLED'))
        """;

    private final JdbcTemplate adminJdbc;
    private final NamedParameterJdbcTemplate named;
    private final TransactionTemplate transaction;

    TableOrderSystemRepositoryImpl(
            @Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction) {
        this.adminJdbc = adminJdbc;
        this.named = new NamedParameterJdbcTemplate(adminJdbc);
        this.transaction = transaction;
    }

    @Override
    public Optional<PlacedTableOrder> find(UUID orderId) {
        return adminJdbc.query("""
            select o.id, o.visit_id, o.customer_id, o.business_id, o.business_display_name, o.reference, v.table_number
            from cartordering.orders o join cartordering.table_visit v on v.id = o.visit_id
            where o.id = ?
            """,
            (rs, rowNum) -> new PlacedTableOrder(
                rs.getObject("id", UUID.class), rs.getObject("visit_id", UUID.class), rs.getObject("customer_id", UUID.class),
                rs.getObject("business_id", UUID.class), rs.getString("business_display_name"), rs.getString("reference"),
                rs.getInt("table_number")), orderId)
            .stream().findFirst();
    }

    @Override
    public List<UUID> expireUnanswered(Instant waitingSinceBefore, Instant now) {
        return adminJdbc.queryForList("""
            update cartordering.orders
            set status = 'CANCELLED', cancelled_at = ?, cancel_reason = 'VENDOR_NO_RESPONSE', updated_at = ?
            where kind = 'TABLE' and status = 'PLACED' and coalesce(paid_at, placed_at) < ?
            returning id
            """, UUID.class, Timestamp.from(now), Timestamp.from(now), Timestamp.from(waitingSinceBefore));
    }

    @Override
    public int closeVisitsWithoutOrders(Instant quietSince, Instant now) {
        return closeWithoutOrders("""
            opened_at < :since and not exists (
                select 1 from cartordering.orders r where r.visit_id = table_visit.id and r.updated_at >= :since)
            """, new MapSqlParameterSource("since", Timestamp.from(quietSince)), now);
    }

    @Override
    public void closeVisitWithoutOrders(UUID tableId, Instant now) {
        closeWithoutOrders("table_id = :tableId", new MapSqlParameterSource("tableId", tableId), now);
    }

    private int closeWithoutOrders(String condition, MapSqlParameterSource parameters, Instant now) {
        var closed = transaction.execute(status -> {
            var ids = named.queryForList(
                "select id from cartordering.table_visit where " + condition + " and " + WITHOUT_ORDERS + " for update skip locked",
                parameters, UUID.class);
            if (ids.isEmpty()) {
                return 0;
            }
            ClosedVisitRows.closeCompany(named, ids, now);
            return named.update(
                "update cartordering.table_visit set closed_at = :now, outcome = 'NOTHING_ORDERED' where id in (:ids) and "
                    + WITHOUT_ORDERS,
                new MapSqlParameterSource("ids", ids).addValue("now", Timestamp.from(now)));
        });
        return closed == null ? 0 : closed;
    }
}
