package com.amansi.loyalty.application;

import com.amansi.loyalty.domain.CardOfCustomer;
import com.amansi.loyalty.domain.LoyaltyGift;

import java.util.List;

public record CustomerLoyalty(List<CardOfCustomer> cards, List<LoyaltyGift> gifts) {
}
