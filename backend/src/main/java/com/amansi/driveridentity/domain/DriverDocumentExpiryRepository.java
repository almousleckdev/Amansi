package com.amansi.driveridentity.domain;

import java.time.Instant;
import java.time.LocalDate;
import java.util.Map;
import java.util.UUID;

public interface DriverDocumentExpiryRepository {
    Map<DocumentType, LocalDate> expiriesOf(UUID driverId);

    void save(UUID driverId, DocumentType type, LocalDate expiresOn, Instant now);
}
