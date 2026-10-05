package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverSupportRequest;
import com.amansi.driveridentity.domain.SupportCategory;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record SupportRequestBody(
    @NotNull SupportCategory category,
    @Nullable UUID deliveryId,
    @NotBlank @Size(max = DriverSupportRequest.MAX_MESSAGE_LENGTH) String message) {
}
