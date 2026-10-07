package com.amansi.paymentscommission.application;

import org.jspecify.annotations.Nullable;

record RefundServiceClaim(RefundStart outcome, @Nullable RefundRequest request) {
}
