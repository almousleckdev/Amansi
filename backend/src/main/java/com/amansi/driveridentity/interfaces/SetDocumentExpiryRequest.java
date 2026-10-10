package com.amansi.driveridentity.interfaces;

import jakarta.validation.constraints.NotNull;

import java.time.LocalDate;

public record SetDocumentExpiryRequest(@NotNull LocalDate expiresOn) {
}
