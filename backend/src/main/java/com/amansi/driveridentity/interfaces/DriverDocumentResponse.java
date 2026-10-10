package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverDocumentView;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;

public record DriverDocumentResponse(
    String type, boolean uploaded, boolean renewable, @Nullable LocalDate expiresOn, String status) {

    static DriverDocumentResponse from(DriverDocumentView view) {
        return new DriverDocumentResponse(
            view.type().name(), view.uploaded(), view.renewable(), view.expiresOn(), view.status().name());
    }
}
