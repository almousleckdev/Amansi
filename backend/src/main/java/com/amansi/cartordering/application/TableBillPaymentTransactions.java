package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PayableTableBill;
import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPayment;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Money;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
public class TableBillPaymentTransactions {

    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final TableBillPaymentRepository payments;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public TableBillPaymentTransactions(
            TableVisitRepository visits, TableOrderRepository orders, TableBillPaymentRepository payments,
            ApplicationEventPublisher events, Clock clock) {
        this.visits = visits;
        this.orders = orders;
        this.payments = payments;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<PayableTableBill> findPayable(UUID customerId, UUID billId) {
        return payments.findPayable(billId);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<TableBillPayment> blocking(UUID customerId, UUID visitId, Money expected) {
        var bill = billOf(found(visits.find(visitId)));
        bill.requirePayable(expected);
        return payments.openOf(visitId).filter(open -> !open.covers(bill));
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<TableBillPayment> open(UUID customerId, UUID visitId) {
        return payments.openOf(found(visits.find(visitId)).id());
    }

    @Transactional
    @CustomerScoped
    public void start(UUID customerId, UUID visitId, Money expected) {
        var visit = found(visits.lock(visitId));
        var bill = billOf(visit);
        if (payments.openOf(visitId).filter(open -> open.covers(bill) && open.amount().equals(expected)).isPresent()) {
            return;
        }
        payments.cancelOpenOf(visitId, clock.instant());
        payments.insert(TableBillPayment.start(visit, billOf(visit), expected, clock.instant()));
    }

    @Transactional
    @CustomerScoped
    public void cancel(UUID customerId, UUID visitId) {
        payments.cancelOpenOf(found(visits.lock(visitId)).id(), clock.instant());
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public void requireDue(UUID customerId, UUID visitId) {
        billOf(found(visits.find(visitId))).requireServedAndDue();
    }

    @Transactional
    @CustomerScoped
    public void askToPayInCash(UUID customerId, UUID visitId) {
        var visit = found(visits.lock(visitId));
        payments.cancelOpenOf(visitId, clock.instant());
        if (visit.cashAskedAt() != null || billOf(visit).dueInCash().isZero()) {
            return;
        }
        visits.askForCash(visitId, clock.instant());
        events.publishEvent(new TableCashAsked(visit.businessId(), visitId, visit.tableNumber()));
    }

    private TableBill billOf(TableVisit visit) {
        return new TableBill(orders.ofVisits(List.of(visit.id())));
    }

    private static TableVisit found(Optional<TableVisit> visit) {
        var present = visit.orElseThrow(() -> new ResourceNotFoundException("table visit not found"));
        present.requireOpen();
        return present;
    }
}
