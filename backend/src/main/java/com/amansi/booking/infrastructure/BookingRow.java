package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingStatus;
import com.amansi.booking.domain.Occasion;
import com.amansi.booking.domain.VisitOutcome;
import com.amansi.sharedkernel.PhoneNumber;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

record BookingRow(
    UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName, String locationName,
    Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note, PhoneNumber contactPhone,
    BookingStatus status, @Nullable String reason, @Nullable Instant respondedAt, boolean hiddenByCustomer,
    boolean unanswered, @Nullable VisitOutcome outcome,
    Instant createdAt, Instant updatedAt) {
}
