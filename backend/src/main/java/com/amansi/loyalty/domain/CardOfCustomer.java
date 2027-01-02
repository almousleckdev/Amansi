package com.amansi.loyalty.domain;

import com.amansi.sharedkernel.Money;

public record CardOfCustomer(LoyaltyCard card, Money minimum) {
}
