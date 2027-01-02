package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PayableTableBill;
import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPayment;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableCompanyRepository;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Money;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
public class TableBillPaymentTransactions {

    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final TableBillPaymentRepository payments;
    private final TableCompanyRepository company;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public TableBillPaymentTransactions(
            TableVisitRepository visits, TableOrderRepository orders, TableBillPaymentRepository payments,
            TableCompanyRepository company, ApplicationEventPublisher events, Clock clock) {
        this.visits = visits;
        this.orders = orders;
        this.payments = payments;
        this.company = company;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<PayableTableBill> findPayable(UUID customerId, UUID billId) {
        return payments.findPayable(customerId, billId);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<TableBillPayment> blocking(UUID customerId, UUID visitId, boolean wholeTable, Money expected) {
        var bill = billOf(found(visits.find(visitId), customerId), customerId, wholeTable);
        bill.requirePayable(expected);
        return ownOpen(customerId, visitId).filter(open -> !open.covers(bill));
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<TableBillPayment> open(UUID customerId, UUID visitId) {
        return payments.openOf(found(visits.find(visitId), customerId).id()).filter(open -> isBy(customerId, open));
    }

    @Transactional
    @CustomerScoped
    public void start(UUID customerId, UUID visitId, boolean wholeTable, Money expected) {
        var visit = found(visits.lock(visitId), customerId);
        var bill = billOf(visit, customerId, wholeTable);
        if (ownOpen(customerId, visitId)
                .filter(open -> open.covers(bill) && open.amount().equals(expected)).isPresent()) {
            return;
        }
        payments.cancelOpenOf(visitId, clock.instant());
        payments.insert(TableBillPayment.start(visit, customerId, bill, expected, clock.instant()));
    }

    @Transactional
    @CustomerScoped
    public void cancel(UUID customerId, UUID visitId) {
        var visit = found(visits.lock(visitId), customerId);
        if (payments.openOf(visitId).filter(open -> isBy(customerId, open)).isPresent()) {
            payments.cancelOpenOf(visit.id(), clock.instant());
        }
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public Optional<TableBillPayment> blockingCash(UUID customerId, UUID visitId, boolean wholeTable) {
        var bill = billOf(found(visits.find(visitId), customerId), customerId, wholeTable);
        bill.requireServedAndDue();
        return overlapping(customerId, visitId, bill);
    }

    @Transactional
    @CustomerScoped
    public void askToPayInCash(UUID customerId, UUID visitId, boolean wholeTable) {
        var visit = found(visits.lock(visitId), customerId);
        var bill = billOf(visit, customerId, wholeTable);
        if (overlapping(customerId, visitId, bill).isPresent()) {
            payments.cancelOpenOf(visitId, clock.instant());
        }
        var person = company.present(visitId, customerId).orElseThrow(TableBillPaymentTransactions::visitNotFound);
        var askedAt = wholeTable ? visit.cashAskedAt() : person.cashAskedAt();
        if (askedAt != null || bill.dueInCash().isZero()) {
            return;
        }
        if (wholeTable) {
            visits.askForCash(visitId, clock.instant());
        } else {
            company.askForCash(person.id(), clock.instant());
        }
        events.publishEvent(new TableCashAsked(visit.businessId(), visitId, visit.tableNumber()));
    }

    private Optional<TableBillPayment> ownOpen(UUID customerId, UUID visitId) {
        var open = payments.openOf(visitId);
        if (open.filter(payment -> !isBy(customerId, payment)).isPresent()) {
            throw paymentInProgress();
        }
        return open;
    }

    private Optional<TableBillPayment> overlapping(UUID customerId, UUID visitId, TableBill bill) {
        var open = payments.openOf(visitId).filter(payment -> payment.overlaps(bill));
        if (open.filter(payment -> !isBy(customerId, payment)).isPresent()) {
            throw paymentInProgress();
        }
        return open;
    }

    private TableBill billOf(TableVisit visit, UUID customerId, boolean wholeTable) {
        var bill = new TableBill(orders.ofVisits(List.of(visit.id())));
        return wholeTable ? bill : bill.orderedBy(customerId);
    }

    private TableVisit found(Optional<TableVisit> visit, UUID customerId) {
        var present = visit.filter(found -> company.present(found.id(), customerId).isPresent())
            .orElseThrow(TableBillPaymentTransactions::visitNotFound);
        present.requireOpen();
        return present;
    }

    private static boolean isBy(UUID customerId, TableBillPayment payment) {
        return payment.customerId().equals(customerId);
    }

    private static ResourceNotFoundException visitNotFound() {
        return new ResourceNotFoundException("table visit not found");
    }

    private static ConflictException paymentInProgress() {
        return new ConflictException("a payment is under way at this table", "TABLE_PAYMENT_IN_PROGRESS", Map.of());
    }
}
