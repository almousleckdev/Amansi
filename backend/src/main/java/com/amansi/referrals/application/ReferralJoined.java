package com.amansi.referrals.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record ReferralJoined(UUID referralId, UUID inviterCustomerId, @Nullable String friendFirstName) {
}
