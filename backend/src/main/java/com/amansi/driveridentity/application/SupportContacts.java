package com.amansi.driveridentity.application;

import org.jspecify.annotations.Nullable;

public record SupportContacts(@Nullable String supportPhone, @Nullable String emergencyPhone) {
}
