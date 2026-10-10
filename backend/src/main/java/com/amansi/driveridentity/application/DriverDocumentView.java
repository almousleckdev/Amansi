package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DocumentStatus;
import com.amansi.driveridentity.domain.DocumentType;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;

public record DriverDocumentView(
    DocumentType type, boolean uploaded, boolean renewable, @Nullable LocalDate expiresOn, DocumentStatus status) {
}
