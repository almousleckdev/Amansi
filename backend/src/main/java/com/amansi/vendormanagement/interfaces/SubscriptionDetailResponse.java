package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.SubscriptionDetail;

import java.util.List;

public record SubscriptionDetailResponse(SubscriptionResponse subscription, List<SubscriptionPaymentResponse> payments) {

    static SubscriptionDetailResponse from(SubscriptionDetail detail) {
        return new SubscriptionDetailResponse(
            SubscriptionResponse.from(detail.subscription()),
            detail.payments().stream().map(SubscriptionPaymentResponse::from).toList());
    }
}
