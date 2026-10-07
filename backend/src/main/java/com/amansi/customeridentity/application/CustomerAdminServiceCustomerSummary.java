package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccountStatus;
import com.amansi.customeridentity.domain.CustomerSignInMethod;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record CustomerAdminServiceCustomerSummary(
    UUID id, @Nullable String phoneNumber, boolean phoneVerified, List<CustomerSignInMethod> signInMethods,
    boolean hasPassword, CustomerAccountStatus status, @Nullable String statusReason,
    @Nullable Instant statusChangedAt, Instant registeredAt) {
}
