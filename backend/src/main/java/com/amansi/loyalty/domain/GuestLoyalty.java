package com.amansi.loyalty.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public record GuestLoyalty(int visits, int visitsNeeded, boolean giftReady) {
}
