package com.amansi.referrals.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record ReferralUnlocked(UUID customerId) {
}
