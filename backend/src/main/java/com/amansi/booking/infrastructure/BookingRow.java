package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.AddedGuest;
import com.amansi.booking.domain.BookingStatus;
import com.amansi.booking.domain.Occasion;
import com.amansi.booking.domain.VisitOutcome;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

record BookingRow(
    UUID id, @Nullable UUID customerId, @Nullable AddedGuest guest, UUID businessId, UUID locationId, String businessDisplayName, String locationName,
    Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note, PhoneNumber contactPhone,
    BookingStatus status, @Nullable String reason, @Nullable Instant respondedAt, boolean hiddenByCustomer,
    boolean unanswered, @Nullable VisitOutcome outcome, @Nullable Instant confirmedAt, @Nullable UUID partyId,
    Instant createdAt, Instant updatedAt) {
}
