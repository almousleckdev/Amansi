package com.amansi.referrals.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record ReferralCustomer(UUID id, @Nullable String phoneNumber, @Nullable String firstName, boolean active) {
}
