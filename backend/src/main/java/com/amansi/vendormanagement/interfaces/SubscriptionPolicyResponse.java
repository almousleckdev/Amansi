package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.SubscriptionPolicy;

public record SubscriptionPolicyResponse(long monthlyFee, String currency, int graceDays) {

    static SubscriptionPolicyResponse from(SubscriptionPolicy policy) {
        return new SubscriptionPolicyResponse(policy.monthlyFee(), "XOF", policy.graceDays());
    }
}
