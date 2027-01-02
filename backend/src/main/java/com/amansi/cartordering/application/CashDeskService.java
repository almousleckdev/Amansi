package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CashCollection;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class CashDeskService {

    private final TableCashService cash;
    private final TablePaymentStopper stopper;

    public CashDeskService(TableCashService cash, TablePaymentStopper stopper) {
        this.cash = cash;
        this.stopper = stopper;
    }

    public CashCollection collect(
            UUID staffAccountId, UUID visitId, Money expected, @Nullable Money tendered, UUID requestId,
            @Nullable UUID personId) {
        cash.paymentToStop(visitId, expected, requestId, personId).ifPresent(stopper::stop);
        return cash.collect(staffAccountId, visitId, expected, tendered, requestId, personId);
    }
}
