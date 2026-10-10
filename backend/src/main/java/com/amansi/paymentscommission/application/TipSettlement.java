package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.PaymentProvider;
import com.amansi.paymentscommission.domain.ProviderPaymentStateStatus;
import com.amansi.paymentscommission.domain.Tip;
import com.amansi.paymentscommission.domain.TipStatus;
import com.amansi.paymentscommission.domain.TipSystemRepository;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.UUID;

@Service
public class TipSettlement {

    private final PaymentProvider provider;
    private final TipSystemRepository tips;
    private final TipCapture capture;
    private final TransactionTemplate transaction;
    private final Clock clock;

    TipSettlement(
            PaymentProvider provider, TipSystemRepository tips, TipCapture capture,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, Clock clock) {
        this.provider = provider;
        this.tips = tips;
        this.capture = capture;
        this.transaction = transaction;
        this.clock = clock;
    }

    public Tip settle(UUID tipId) {
        return transaction.execute(status -> settleLocked(tipId));
    }

    private Tip settleLocked(UUID tipId) {
        var tip = tips.findByIdForUpdate(tipId).orElseThrow(() -> new ResourceNotFoundException("tip not found"));
        if (tip.status() != TipStatus.PENDING && tip.status() != TipStatus.FAILED) {
            return tip;
        }
        var state = provider.retrieve(tip.providerReference());
        var now = clock.instant();
        if (state.status() == ProviderPaymentStateStatus.SUCCEEDED) {
            capture.capture(tip, state.amountMinorUnits(), state.currency(), now);
        } else if (state.status() == ProviderPaymentStateStatus.CANCELLED && tip.status() == TipStatus.PENDING) {
            tip.fail(now);
            tips.save(tip);
        }
        return tip;
    }
}
