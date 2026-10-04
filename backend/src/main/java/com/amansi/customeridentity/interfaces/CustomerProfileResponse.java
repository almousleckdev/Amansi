package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.domain.CustomerAccount;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CustomerProfileResponse(
    UUID id,
    @Nullable String phoneNumber,
    @Nullable String name,
    @Nullable String email,
    @Nullable String avatarUrl,
    boolean hasPassword) {

    public static CustomerProfileResponse from(CustomerAccount account) {
        return new CustomerProfileResponse(
            account.id(),
            account.phoneNumber() != null ? account.phoneNumber().value() : null,
            account.name(),
            account.email() != null ? account.email().value() : null,
            account.avatarUrl(),
            account.hasPassword());
    }
}
