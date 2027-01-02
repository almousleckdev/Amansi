package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitOutcome;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.cartordering.domain.VisitClosing;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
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
class TableVisitRepositoryImpl implements TableVisitRepository {

    private static final String SELECT = """
        select id, business_id, location_id, table_id, table_number, customer_id, business_display_name, location_name,
               party_size, opened_at, cash_asked_at, closed_at, outcome, unpaid_minor_units, close_reason, closed_by
        from cartordering.table_visit
        """;

    private final JdbcTemplate jdbc;

    TableVisitRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean open(TableVisit visit) {
        return jdbc.update("""
            insert into cartordering.table_visit
                (id, business_id, location_id, table_id, table_number, customer_id, business_display_name, location_name,
                 party_size, opened_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict do nothing
            """,
            visit.id(), visit.businessId(), visit.locationId(), visit.tableId(), visit.tableNumber(), visit.customerId(),
            visit.businessDisplayName(), visit.locationName(), visit.partySize(), Timestamp.from(visit.openedAt())) == 1;
    }

    @Override
    public Optional<TableVisit> find(UUID visitId) {
        return first(SELECT + " where id = ?", visitId);
    }

    @Override
    public List<TableVisit> ofIds(Collection<UUID> visitIds) {
        return jdbc.query(
            SELECT + " where id = any(?)", TableVisitRepositoryImpl::mapRow, (Object) visitIds.toArray(UUID[]::new));
    }

    @Override
    public Optional<TableVisit> lock(UUID visitId) {
        return first(SELECT + " where id = ? for update", visitId);
    }

    @Override
    public Optional<TableVisit> findOpenOfCustomer(UUID customerId, UUID locationId) {
        return first(SELECT + " where customer_id = ? and location_id = ? and closed_at is null", customerId, locationId);
    }

    @Override
    public List<TableVisit> openOfCustomer(UUID customerId) {
        return jdbc.query(
            SELECT + " where customer_id = ? and closed_at is null order by opened_at desc",
            TableVisitRepositoryImpl::mapRow, customerId);
    }

    @Override
    public Page<TableVisit> ofCustomer(UUID customerId, PageRequest pageRequest) {
        var items = jdbc.query(
            SELECT + " where customer_id = ? order by opened_at desc, id limit ? offset ?",
            TableVisitRepositoryImpl::mapRow, customerId, pageRequest.size(), pageRequest.offset());
        var total = jdbc.queryForObject(
            "select count(*) from cartordering.table_visit where customer_id = ?", Long.class, customerId);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public List<TableVisit> openAt(UUID locationId) {
        return jdbc.query(
            SELECT + " where location_id = ? and closed_at is null order by table_number",
            TableVisitRepositoryImpl::mapRow, locationId);
    }

    @Override
    public Page<TableVisit> closedOfBusiness(@Nullable TableVisitOutcome outcome, PageRequest pageRequest) {
        var wanted = outcome == null ? null : outcome.name();
        var condition = " where closed_at is not null and outcome <> 'NOTHING_ORDERED' and (?::text is null or outcome = ?)";
        var items = jdbc.query(
            SELECT + condition + " order by closed_at desc, id limit ? offset ?",
            TableVisitRepositoryImpl::mapRow, wanted, wanted, pageRequest.size(), pageRequest.offset());
        var total = jdbc.queryForObject(
            "select count(*) from cartordering.table_visit" + condition, Long.class, wanted, wanted);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public boolean isOpenAtTable(UUID tableId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from cartordering.table_visit where table_id = ? and closed_at is null)",
            Boolean.class, tableId));
    }

    @Override
    public void askForCash(UUID visitId, Instant now) {
        jdbc.update("update cartordering.table_visit set cash_asked_at = ? where id = ?", Timestamp.from(now), visitId);
    }

    @Override
    public void forgetCashRequest(UUID visitId) {
        jdbc.update("update cartordering.table_visit set cash_asked_at = null where id = ?", visitId);
    }

    @Override
    public void close(TableVisit visit) {
        var closing = Objects.requireNonNull(visit.closing());
        jdbc.update("""
            update cartordering.table_visit
            set closed_at = ?, outcome = ?, unpaid_minor_units = ?, close_reason = ?, closed_by = ?
            where id = ? and closed_at is null
            """,
            Timestamp.from(closing.closedAt()), closing.outcome().name(), closing.unpaidMinorUnits(), closing.reason(),
            closing.closedBy(), visit.id());
    }

    private Optional<TableVisit> first(String sql, Object... parameters) {
        return jdbc.query(sql, TableVisitRepositoryImpl::mapRow, parameters).stream().findFirst();
    }

    private static TableVisit mapRow(ResultSet rs, int rowNum) throws SQLException {
        var closedAt = rs.getTimestamp("closed_at");
        var cashAskedAt = rs.getTimestamp("cash_asked_at");
        var closing = closedAt == null ? null : new VisitClosing(
            closedAt.toInstant(), TableVisitOutcome.valueOf(rs.getString("outcome")), rs.getLong("unpaid_minor_units"),
            rs.getString("close_reason"), rs.getObject("closed_by", UUID.class));
        return new TableVisit(
            rs.getObject("id", UUID.class), rs.getObject("business_id", UUID.class),
            rs.getObject("location_id", UUID.class), rs.getObject("table_id", UUID.class), rs.getInt("table_number"),
            rs.getObject("customer_id", UUID.class), rs.getString("business_display_name"), rs.getString("location_name"),
            rs.getInt("party_size"), rs.getTimestamp("opened_at").toInstant(),
            cashAskedAt == null ? null : cashAskedAt.toInstant(), closing);
    }
}
