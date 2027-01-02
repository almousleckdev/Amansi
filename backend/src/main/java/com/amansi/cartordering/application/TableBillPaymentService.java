package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBillPayment;
import com.amansi.sharedkernel.Money;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class TableBillPaymentService {

    private final TableBillPaymentTransactions transactions;
    private final TableOrderService visits;
    private final TablePaymentStopper stopper;

    public TableBillPaymentService(
            TableBillPaymentTransactions transactions, TableOrderService visits, TablePaymentStopper stopper) {
        this.transactions = transactions;
        this.visits = visits;
        this.stopper = stopper;
    }

    public TableVisitView start(UUID customerId, UUID visitId, boolean wholeTable, Money expected) {
        transactions.blocking(customerId, visitId, wholeTable, expected).ifPresent(this::stop);
        transactions.start(customerId, visitId, wholeTable, expected);
        return visits.get(customerId, visitId);
    }

    public TableVisitView cancel(UUID customerId, UUID visitId) {
        transactions.open(customerId, visitId).ifPresent(this::stop);
        transactions.cancel(customerId, visitId);
        return visits.get(customerId, visitId);
    }

    public TableVisitView askToPayInCash(UUID customerId, UUID visitId, boolean wholeTable) {
        transactions.blockingCash(customerId, visitId, wholeTable).ifPresent(this::stop);
        transactions.askToPayInCash(customerId, visitId, wholeTable);
        return visits.get(customerId, visitId);
    }

    private void stop(TableBillPayment payment) {
        stopper.stop(payment.id());
    }
}
