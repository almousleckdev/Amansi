package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.Tip;
import com.amansi.paymentscommission.domain.TipStatus;
import com.amansi.paymentscommission.domain.TipSystemRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

import java.time.Instant;

@Component
class TipCapture {

    private final TipSystemRepository tips;
    private final ApplicationEventPublisher events;

    TipCapture(TipSystemRepository tips, ApplicationEventPublisher events) {
        this.tips = tips;
        this.events = events;
    }

    String capture(Tip tip, long amountMinorUnits, String currency, Instant now) {
        if (!tip.matches(amountMinorUnits, currency)) {
            return PaymentCapture.REJECTED;
        }
        if (tip.status() != TipStatus.PENDING && tip.status() != TipStatus.FAILED) {
            return PaymentCapture.IGNORED;
        }
        tip.capture(now);
        tips.save(tip);
        events.publishEvent(new TipReceived(tip.id(), tip.driverId(), tip.orderReference(), tip.amount()));
        return PaymentCapture.APPLIED;
    }
}
