package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TableCall;
import com.amansi.cartordering.domain.TableCallReason;
import com.amansi.cartordering.domain.TableCompany;
import com.amansi.cartordering.domain.TableJoinRequest;
import com.amansi.cartordering.domain.TableJoinStatus;
import com.amansi.cartordering.domain.TablePerson;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import static com.amansi.cartordering.infrastructure.OrderRows.instantOf;

final class TableCompanyRows {

    static final String PERSON = """
        select id, visit_id, business_id, location_id, customer_id, joined_at, left_at, cash_asked_at
        from cartordering.table_visit_person
        """;
    static final String REQUEST = """
        select id, visit_id, business_id, customer_id, asked_at, status from cartordering.table_join_request
        """;
    static final String CALL = """
        select id, visit_id, business_id, customer_id, reason, called_at, answered_at from cartordering.table_call
        """;

    private TableCompanyRows() {
    }

    static Map<UUID, TableCompany> ofVisits(JdbcTemplate jdbc, Collection<UUID> visitIds, Instant now) {
        Object ids = visitIds.toArray(UUID[]::new);
        var people = jdbc.query(PERSON + " where visit_id = any(?) order by joined_at, id", TableCompanyRows::person, ids)
            .stream().collect(Collectors.groupingBy(TablePerson::visitId));
        var waiting = jdbc.query(
                REQUEST + " where visit_id = any(?) and status = 'WAITING' order by asked_at, id",
                TableCompanyRows::request, ids)
            .stream().filter(request -> request.isWaiting(now)).collect(Collectors.groupingBy(TableJoinRequest::visitId));
        var calls = jdbc.query(
                CALL + " where visit_id = any(?) and closed_at is null order by called_at", TableCompanyRows::call, ids)
            .stream().collect(Collectors.toMap(TableCall::visitId, Function.identity(), (earlier, later) -> later));
        var payers = payers(jdbc, ids);
        return visitIds.stream().distinct().collect(Collectors.toMap(Function.identity(), visitId -> new TableCompany(
            visitId, people.getOrDefault(visitId, List.of()), waiting.getOrDefault(visitId, List.of()), calls.get(visitId),
            payers.getOrDefault(visitId, Map.of()))));
    }

    private static Map<UUID, Map<UUID, UUID>> payers(JdbcTemplate jdbc, Object visitIds) {
        var payers = new HashMap<UUID, Map<UUID, UUID>>();
        jdbc.query("""
            select b.visit_id, b.customer_id, o.order_id
            from cartordering.table_bill_payment b
            join cartordering.table_bill_payment_order o on o.bill_id = b.id
            where b.status = 'PAID' and b.visit_id = any(?)
            """,
            (RowCallbackHandler) rs -> payers.computeIfAbsent(rs.getObject("visit_id", UUID.class), id -> new HashMap<>())
                .put(rs.getObject("order_id", UUID.class), rs.getObject("customer_id", UUID.class)), visitIds);
        return payers;
    }

    static TablePerson person(ResultSet rs, int rowNum) throws SQLException {
        return new TablePerson(
            rs.getObject("id", UUID.class), rs.getObject("visit_id", UUID.class), rs.getObject("business_id", UUID.class),
            rs.getObject("location_id", UUID.class), rs.getObject("customer_id", UUID.class),
            rs.getTimestamp("joined_at").toInstant(), instantOf(rs.getTimestamp("left_at")),
            instantOf(rs.getTimestamp("cash_asked_at")));
    }

    static TableJoinRequest request(ResultSet rs, int rowNum) throws SQLException {
        return new TableJoinRequest(
            rs.getObject("id", UUID.class), rs.getObject("visit_id", UUID.class), rs.getObject("business_id", UUID.class),
            rs.getObject("customer_id", UUID.class), rs.getTimestamp("asked_at").toInstant(),
            TableJoinStatus.valueOf(rs.getString("status")));
    }

    static TableCall call(ResultSet rs, int rowNum) throws SQLException {
        return new TableCall(
            rs.getObject("id", UUID.class), rs.getObject("visit_id", UUID.class), rs.getObject("business_id", UUID.class),
            rs.getObject("customer_id", UUID.class), TableCallReason.valueOf(rs.getString("reason")),
            rs.getTimestamp("called_at").toInstant(), instantOf(rs.getTimestamp("answered_at")));
    }
}
