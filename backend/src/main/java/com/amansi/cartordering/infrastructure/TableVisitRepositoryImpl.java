package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitOutcome;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.UUID;

@Repository
class TableVisitRepositoryImpl implements TableVisitRepository {

    private static final String AT_THE_TABLE = """
         where closed_at is null and exists (
            select 1 from cartordering.table_visit_person p
            where p.visit_id = table_visit.id and p.customer_id = ? and p.left_at is null)
        """;
    private static final String TOOK_PART = """
         where exists (
            select 1 from cartordering.table_visit_person p
            where p.visit_id = table_visit.id and p.customer_id = ? and (p.left_at is null or exists (
                select 1 from cartordering.orders o where o.visit_id = p.visit_id and o.customer_id = p.customer_id)))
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
        return first(TableVisitRows.SELECT + " where id = ?", visitId);
    }

    @Override
    public List<TableVisit> ofIds(Collection<UUID> visitIds) {
        return jdbc.query(
            TableVisitRows.SELECT + " where id = any(?)", TableVisitRows::map, (Object) visitIds.toArray(UUID[]::new));
    }

    @Override
    public Optional<TableVisit> lock(UUID visitId) {
        return first(TableVisitRows.SELECT + " where id = ? for update", visitId);
    }

    @Override
    public Optional<TableVisit> findOpenOfCustomer(UUID customerId, UUID locationId) {
        return first(TableVisitRows.SELECT + AT_THE_TABLE + " and location_id = ?", customerId, locationId);
    }

    @Override
    public List<TableVisit> openOfCustomer(UUID customerId) {
        return jdbc.query(
            TableVisitRows.SELECT + AT_THE_TABLE + " order by opened_at desc",
            TableVisitRows::map, customerId);
    }

    @Override
    public Page<TableVisit> ofCustomer(UUID customerId, PageRequest pageRequest) {
        var items = jdbc.query(
            TableVisitRows.SELECT + TOOK_PART + " order by opened_at desc, id limit ? offset ?",
            TableVisitRows::map, customerId, pageRequest.size(), pageRequest.offset());
        var total = jdbc.queryForObject(
            "select count(*) from cartordering.table_visit" + TOOK_PART, Long.class, customerId);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public List<TableVisit> openAt(UUID locationId) {
        return jdbc.query(
            TableVisitRows.SELECT + " where location_id = ? and closed_at is null order by table_number",
            TableVisitRows::map, locationId);
    }

    @Override
    public Page<TableVisit> closedOfBusiness(@Nullable TableVisitOutcome outcome, PageRequest pageRequest) {
        var wanted = outcome == null ? null : outcome.name();
        var condition = " where closed_at is not null and outcome <> 'NOTHING_ORDERED' and (?::text is null or outcome = ?)";
        var items = jdbc.query(
            TableVisitRows.SELECT + condition + " order by closed_at desc, id limit ? offset ?",
            TableVisitRows::map, wanted, wanted, pageRequest.size(), pageRequest.offset());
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
    public void growParty(UUID visitId, int people) {
        jdbc.update("update cartordering.table_visit set party_size = ? where id = ?", people, visitId);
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
        ClosedVisitRows.closeCompany(new NamedParameterJdbcTemplate(jdbc), List.of(visit.id()), closing.closedAt());
    }

    private Optional<TableVisit> first(String sql, Object... parameters) {
        return jdbc.query(sql, TableVisitRows::map, parameters).stream().findFirst();
    }
}
