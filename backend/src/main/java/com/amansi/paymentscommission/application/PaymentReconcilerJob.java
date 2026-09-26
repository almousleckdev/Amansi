package com.amansi.paymentscommission.application;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class PaymentReconcilerJob {

    private final PaymentReconciler reconciler;

    public PaymentReconcilerJob(PaymentReconciler reconciler) {
        this.reconciler = reconciler;
    }

    @Scheduled(fixedDelayString = "${amansi.payments.reconcile-interval:PT10S}")
    public void runOnce() {
        reconciler.runOnce();
    }
}
