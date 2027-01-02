package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableCompanyRepository;
import com.amansi.cartordering.domain.TableJoinRequest;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TablePerson;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
public class TableJoinTransactions {

    private final TableCompanyRepository company;
    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final TableBillPaymentRepository payments;
    private final TableJoinDesk desk;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public TableJoinTransactions(
            TableCompanyRepository company, TableVisitRepository visits, TableOrderRepository orders,
            TableBillPaymentRepository payments, TableJoinDesk desk, ApplicationEventPublisher events, Clock clock) {
        this.company = company;
        this.visits = visits;
        this.orders = orders;
        this.payments = payments;
        this.desk = desk;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public TableSeat seat(UUID customerId, TableVisit visit) {
        if (company.present(visit.id(), customerId).isPresent()) {
            return new TableSeat(TableSeatState.YOURS, visit.id(), null);
        }
        return new TableSeat(TableSeatState.IN_USE, null, waiting(visit.id(), customerId).orElse(null));
    }

    @Transactional
    @CustomerScoped
    public TableJoinRequest ask(UUID customerId, TableVisit visit, List<UUID> peopleAtTheTable) {
        if (company.present(visit.id(), customerId).isPresent()) {
            throw new ConflictException("you are already at this table", "TABLE_ALREADY_JOINED", Map.of());
        }
        visits.findOpenOfCustomer(customerId, visit.locationId()).ifPresent(own -> {
            throw new ConflictException(
                "another table is still open for this customer", "TABLE_VISIT_ELSEWHERE", Map.of("table", own.tableNumber()));
        });
        var waiting = waiting(visit.id(), customerId);
        if (waiting.isPresent()) {
            return waiting.get();
        }
        var now = clock.instant();
        company.closeWaiting(visit.id(), customerId, now);
        var request = TableJoinRequest.ask(visit, customerId, company.requestsOf(visit.id(), customerId), now);
        if (!company.insert(request)) {
            return waiting(visit.id(), customerId).orElseThrow(TableJoinTransactions::requestNotFound);
        }
        events.publishEvent(new TableJoinAsked(
            visit.businessId(), visit.id(), visit.tableNumber(), request.id(), peopleAtTheTable));
        return request;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public TableJoinRequest request(UUID customerId, UUID requestId) {
        return ownRequest(customerId, requestId);
    }

    @Transactional
    @CustomerScoped
    public void withdraw(UUID customerId, UUID requestId) {
        company.closeWaiting(ownRequest(customerId, requestId).visitId(), customerId, clock.instant());
    }

    @Transactional
    @CustomerScoped
    public void answer(UUID customerId, UUID visitId, UUID requestId, boolean welcome) {
        var visit = visits.lock(visitId).orElseThrow(TableJoinTransactions::visitNotFound);
        presentAt(visitId, customerId);
        desk.answer(visit, requestId, welcome, customerId);
    }

    @Transactional
    @CustomerScoped
    public void leave(UUID customerId, UUID visitId) {
        var visit = visits.lock(visitId).orElseThrow(TableJoinTransactions::visitNotFound);
        desk.leave(
            visit, presentAt(visitId, customerId), new TableBill(orders.ofVisits(List.of(visitId))),
            payments.openOf(visitId));
    }

    private TablePerson presentAt(UUID visitId, UUID customerId) {
        return company.present(visitId, customerId).orElseThrow(TableJoinTransactions::visitNotFound);
    }

    private Optional<TableJoinRequest> waiting(UUID visitId, UUID customerId) {
        return company.requestsOf(visitId, customerId).stream()
            .filter(request -> request.isWaiting(clock.instant())).findFirst();
    }

    private TableJoinRequest ownRequest(UUID customerId, UUID requestId) {
        return company.findRequest(requestId).filter(request -> request.customerId().equals(customerId))
            .orElseThrow(TableJoinTransactions::requestNotFound);
    }

    private static ResourceNotFoundException requestNotFound() {
        return new ResourceNotFoundException("request not found");
    }

    private static ResourceNotFoundException visitNotFound() {
        return new ResourceNotFoundException("table visit not found");
    }
}
