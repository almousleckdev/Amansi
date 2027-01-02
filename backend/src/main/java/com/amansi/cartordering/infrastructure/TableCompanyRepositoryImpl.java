package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TableCall;
import com.amansi.cartordering.domain.TableCompany;
import com.amansi.cartordering.domain.TableCompanyRepository;
import com.amansi.cartordering.domain.TableJoinRequest;
import com.amansi.cartordering.domain.TablePerson;
import com.amansi.platform.api.ConflictException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
class TableCompanyRepositoryImpl implements TableCompanyRepository {

    private final JdbcTemplate jdbc;

    TableCompanyRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Map<UUID, TableCompany> ofVisits(Collection<UUID> visitIds, Instant now) {
        return TableCompanyRows.ofVisits(jdbc, visitIds, now);
    }

    @Override
    public Optional<TablePerson> present(UUID visitId, UUID customerId) {
        return jdbc.query(
            TableCompanyRows.PERSON + " where visit_id = ? and customer_id = ? and left_at is null",
            TableCompanyRows::person, visitId, customerId).stream().findFirst();
    }

    @Override
    public Optional<TablePerson> findPerson(UUID visitId, UUID personId) {
        return jdbc.query(
            TableCompanyRows.PERSON + " where visit_id = ? and id = ?", TableCompanyRows::person, visitId, personId)
            .stream().findFirst();
    }

    @Override
    public boolean seat(TablePerson person) {
        return jdbc.update("""
            insert into cartordering.table_visit_person (id, visit_id, business_id, location_id, customer_id, joined_at)
            values (?, ?, ?, ?, ?, ?)
            on conflict do nothing
            """,
            person.id(), person.visitId(), person.businessId(), person.locationId(), person.customerId(),
            Timestamp.from(person.joinedAt())) == 1;
    }

    @Override
    public void leave(UUID personId, Instant now) {
        jdbc.update(
            "update cartordering.table_visit_person set left_at = ? where id = ? and left_at is null",
            Timestamp.from(now), personId);
    }

    @Override
    public void askForCash(UUID personId, Instant now) {
        jdbc.update(
            "update cartordering.table_visit_person set cash_asked_at = ? where id = ?", Timestamp.from(now), personId);
    }

    @Override
    public void forgetCashRequest(UUID personId) {
        jdbc.update("update cartordering.table_visit_person set cash_asked_at = null where id = ?", personId);
    }

    @Override
    public List<TableJoinRequest> requestsOf(UUID visitId, UUID customerId) {
        return jdbc.query(
            TableCompanyRows.REQUEST + " where visit_id = ? and customer_id = ? order by asked_at",
            TableCompanyRows::request, visitId, customerId);
    }

    @Override
    public Optional<TableJoinRequest> findRequest(UUID requestId) {
        return jdbc.query(TableCompanyRows.REQUEST + " where id = ?", TableCompanyRows::request, requestId)
            .stream().findFirst();
    }

    @Override
    public boolean insert(TableJoinRequest request) {
        return jdbc.update("""
            insert into cartordering.table_join_request (id, visit_id, business_id, customer_id, asked_at, status)
            values (?, ?, ?, ?, ?, ?)
            on conflict do nothing
            """,
            request.id(), request.visitId(), request.businessId(), request.customerId(), Timestamp.from(request.askedAt()),
            request.status().name()) == 1;
    }

    @Override
    public void answer(TableJoinRequest request, UUID answeredBy, Instant now) {
        var changed = jdbc.update("""
            update cartordering.table_join_request set status = ?, answered_at = ?, answered_by = ?
            where id = ? and status = 'WAITING'
            """,
            request.status().name(), Timestamp.from(now), answeredBy, request.id());
        if (changed != 1) {
            throw new ConflictException("this request is over", "TABLE_JOIN_OVER", Map.of());
        }
    }

    @Override
    public void closeWaiting(UUID visitId, UUID customerId, Instant now) {
        jdbc.update("""
            update cartordering.table_join_request set status = 'CLOSED', answered_at = ?
            where visit_id = ? and customer_id = ? and status = 'WAITING'
            """,
            Timestamp.from(now), visitId, customerId);
    }

    @Override
    public Optional<TableCall> latestCall(UUID visitId) {
        return jdbc.query(
            TableCompanyRows.CALL + " where visit_id = ? and closed_at is null order by called_at desc limit 1",
            TableCompanyRows::call, visitId).stream().findFirst();
    }

    @Override
    public boolean insert(TableCall call) {
        return jdbc.update("""
            insert into cartordering.table_call (id, visit_id, business_id, customer_id, reason, called_at)
            values (?, ?, ?, ?, ?, ?)
            on conflict do nothing
            """,
            call.id(), call.visitId(), call.businessId(), call.customerId(), call.reason().name(),
            Timestamp.from(call.calledAt())) == 1;
    }

    @Override
    public boolean answerCall(UUID visitId, UUID callId, UUID staffAccountId, Instant now) {
        return jdbc.update("""
            update cartordering.table_call set answered_at = ?, answered_by = ?
            where id = ? and visit_id = ? and answered_at is null and closed_at is null
            """,
            Timestamp.from(now), staffAccountId, callId, visitId) == 1;
    }
}
