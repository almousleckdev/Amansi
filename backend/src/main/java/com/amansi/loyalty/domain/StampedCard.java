package com.amansi.loyalty.domain;

import java.util.UUID;

public record StampedCard(UUID stampId, LoyaltyCard card, boolean completed) {
}
