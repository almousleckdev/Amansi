package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.SubscriptionPayment;

import java.util.List;

public record SubscriptionDetail(SubscriptionView subscription, List<SubscriptionPayment> payments) {
}
