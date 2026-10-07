package com.amansi.paymentscommission.application;

import com.amansi.sharedkernel.Money;

record RefundRequest(String providerReference, Money amount, String idempotencyKey) {
}
