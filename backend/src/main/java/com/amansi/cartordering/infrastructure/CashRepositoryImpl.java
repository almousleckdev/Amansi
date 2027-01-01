package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.CashCollection;
import com.amansi.cartordering.domain.CashFigures;
import com.amansi.cartordering.domain.CashRepository;
import com.amansi.cartordering.domain.CashReversal;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.UUID;

@Repository
class CashRepositoryImpl implements CashRepository {

    private static final String SELECT = """
        select c.id, c.business_id, c.visit_id, c.amount_minor_units, c.tendered_minor_units, c.currency, c.collected_by,
               c.collected_at, c.request_id, r.reason, r.reversed_by, r.reversed_at,
               array(select order_id from cartordering.cash_collection_order o where o.collection_id = c.id) as order_ids
        from cartordering.cash_collection c
        left join cartordering.cash_reversal r on r.collection_id = c.id
        where c.visit_id = any(?)
        """;

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    CashRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public void insert(CashCollection collection) {
        var tendered = collection.tendered();
        jdbc.update("""
            insert into cartordering.cash_collection
                (id, business_id, visit_id, amount_minor_units, tendered_minor_units, currency, collected_by, collected_at,
                 request_id)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            collection.id(), collection.businessId(), collection.visitId(), collection.amount().amountMinorUnits(),
            tendered == null ? null : tendered.amountMinorUnits(), collection.amount().currency().name(),
            collection.collectedBy(), Timestamp.from(collection.collectedAt()), collection.requestId());
        jdbc.batchUpdate(
            "insert into cartordering.cash_collection_order (collection_id, order_id, business_id) values (?, ?, ?)",
            collection.orderIds().stream()
                .map(orderId -> new Object[] {collection.id(), orderId, collection.businessId()}).toList());
    }

    @Override
    public void insert(CashCollection collection, CashReversal reversal) {
        jdbc.update("""
            insert into cartordering.cash_reversal (collection_id, business_id, reason, reversed_by, reversed_at)
            values (?, ?, ?, ?, ?)
            """,
            collection.id(), collection.businessId(), reversal.reason(), reversal.reversedBy(),
            Timestamp.from(reversal.reversedAt()));
    }

    @Override
    public Optional<CashCollection> findByRequestId(UUID visitId, UUID requestId) {
        return jdbc.query(SELECT + " and c.request_id = ?", CashRepositoryImpl::mapRow, new UUID[] {visitId}, requestId)
            .stream().findFirst();
    }

    @Override
    public List<CashCollection> ofVisits(Collection<UUID> visitIds) {
        return jdbc.query(
            SELECT + " order by c.collected_at, c.id", CashRepositoryImpl::mapRow, (Object) visitIds.toArray(UUID[]::new));
    }

    @Override
    public CashFigures figures(Instant start, Instant endExclusive) {
        return Objects.requireNonNull(named.queryForObject("""
            select (select count(*) from cartordering.cash_collection
                    where collected_at >= :start and collected_at < :end) as collections,
                   (select coalesce(sum(amount_minor_units), 0) from cartordering.cash_collection
                    where collected_at >= :start and collected_at < :end) as collected,
                   (select coalesce(sum(c.amount_minor_units), 0) from cartordering.cash_reversal r
                    join cartordering.cash_collection c on c.id = r.collection_id
                    where r.reversed_at >= :start and r.reversed_at < :end) as reversed,
                   (select count(*) from cartordering.table_visit
                    where outcome = 'LEFT_UNPAID' and closed_at >= :start and closed_at < :end) as visits_left_unpaid,
                   (select coalesce(sum(unpaid_minor_units), 0) from cartordering.table_visit
                    where outcome = 'LEFT_UNPAID' and closed_at >= :start and closed_at < :end) as left_unpaid
            """,
            new MapSqlParameterSource("start", Timestamp.from(start)).addValue("end", Timestamp.from(endExclusive)),
            (rs, rowNum) -> new CashFigures(
                rs.getLong("collections"), rs.getLong("collected"), rs.getLong("reversed"),
                rs.getLong("visits_left_unpaid"), rs.getLong("left_unpaid"))));
    }

    private static CashCollection mapRow(ResultSet rs, int rowNum) throws SQLException {
        var currency = CurrencyCode.valueOf(rs.getString("currency"));
        var tendered = rs.getObject("tendered_minor_units", Long.class);
        var id = rs.getObject("id", UUID.class);
        var reversedAt = rs.getTimestamp("reversed_at");
        return new CashCollection(
            id, rs.getObject("business_id", UUID.class), rs.getObject("visit_id", UUID.class),
            Money.of(rs.getLong("amount_minor_units"), currency), tendered == null ? null : Money.of(tendered, currency),
            rs.getObject("collected_by", UUID.class), rs.getTimestamp("collected_at").toInstant(),
            rs.getObject("request_id", UUID.class), List.of((UUID[]) rs.getArray("order_ids").getArray()),
            reversedAt == null ? null : new CashReversal(
                id, rs.getString("reason"), rs.getObject("reversed_by", UUID.class), reversedAt.toInstant()));
    }
}
