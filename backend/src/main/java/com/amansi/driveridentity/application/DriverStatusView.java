package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountStatus;
import org.jspecify.annotations.Nullable;

public record DriverStatusView(DriverAccountStatus status, @Nullable String statusReason, boolean canResubmit) {
}
