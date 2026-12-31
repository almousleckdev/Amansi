package com.amansi.booking.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class Booking {

    public static final int MAX_NOTE_LENGTH = 500;
    public static final int MAX_REASON_LENGTH = 200;
    public static final int MAX_ITEMS = 20;
    public static final Duration SHORTEST_VISIT = Duration.ofHours(1);
    public static final Duration LONGEST_VISIT = Duration.ofHours(4);

    private final UUID id;
    private final UUID customerId;
    private final UUID businessId;
    private final UUID locationId;
    private final String locationName;
    private final String businessDisplayName;
    private Instant startsAt;
    private Duration visit;
    private int partySize;
    private Occasion occasion;
    private @Nullable String note;
    private PhoneNumber contactPhone;
    private List<BookingItem> items;
    private final Instant createdAt;
    private BookingStatus status;
    private @Nullable String reason;
    private @Nullable Instant respondedAt;
    private boolean hiddenByCustomer;
    private Instant updatedAt;

    private Booking(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String locationName,
            String businessDisplayName, Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note,
            PhoneNumber contactPhone, List<BookingItem> items, BookingStatus status, @Nullable String reason,
            @Nullable Instant respondedAt, boolean hiddenByCustomer, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.customerId = customerId;
        this.businessId = businessId;
        this.locationId = locationId;
        this.locationName = locationName;
        this.businessDisplayName = businessDisplayName;
        this.startsAt = startsAt;
        this.visit = visit;
        this.partySize = partySize;
        this.occasion = occasion;
        this.note = note;
        this.contactPhone = contactPhone;
        this.items = List.copyOf(items);
        this.status = status;
        this.reason = reason;
        this.respondedAt = respondedAt;
        this.hiddenByCustomer = hiddenByCustomer;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Booking request(
            UUID customerId, UUID businessId, UUID locationId, String locationName, String businessDisplayName,
            Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note, PhoneNumber contactPhone,
            List<BookingItem> items, Instant now) {
        requireValidDetails(visit, partySize, items);
        return new Booking(
            UUID.randomUUID(), customerId, businessId, locationId, locationName, businessDisplayName, startsAt,
            visit, partySize, occasion, normalizedNote(note), contactPhone, items, BookingStatus.PENDING, null, null, false,
            now, now);
    }

    public static Booking reconstitute(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String locationName,
            String businessDisplayName, Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note,
            PhoneNumber contactPhone, List<BookingItem> items, BookingStatus status, @Nullable String reason,
            @Nullable Instant respondedAt, boolean hiddenByCustomer, Instant createdAt, Instant updatedAt) {
        return new Booking(
            id, customerId, businessId, locationId, locationName, businessDisplayName, startsAt, visit, partySize,
            occasion, note, contactPhone, items, status, reason, respondedAt, hiddenByCustomer, createdAt, updatedAt);
    }

    public void accept(Instant now) {
        requireAnswerable(BookingStatus.PENDING, "accepted", now);
        this.status = BookingStatus.ACCEPTED;
        this.respondedAt = now;
        this.updatedAt = now;
    }

    public void decline(Instant now, String reason) {
        requireAnswerable(BookingStatus.PENDING, "declined", now);
        this.reason = requiredReason(reason);
        this.status = BookingStatus.DECLINED;
        this.respondedAt = now;
        this.updatedAt = now;
    }

    public void cancelByCustomer(Instant now, String reason) {
        requireNotStarted(now);
        requireOpen("cancelled");
        this.reason = requiredReason(reason);
        this.status = BookingStatus.CANCELLED;
        this.updatedAt = now;
    }

    public void revise(
            Instant now, Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note,
            PhoneNumber contactPhone, List<BookingItem> items) {
        requireNotStarted(now);
        requireOpen("changed");
        requireValidDetails(visit, partySize, items);
        this.startsAt = startsAt;
        this.visit = visit;
        this.partySize = partySize;
        this.occasion = occasion;
        this.note = normalizedNote(note);
        this.contactPhone = contactPhone;
        this.items = List.copyOf(items);
        this.status = BookingStatus.PENDING;
        this.reason = null;
        this.respondedAt = null;
        this.updatedAt = now;
    }

    private void requireOpen(String action) {
        if (!status.isOpen()) {
            throw new ConflictException("this booking can no longer be " + action);
        }
    }

    private static void requireValidDetails(Duration visit, int partySize, List<BookingItem> items) {
        if (visit.compareTo(SHORTEST_VISIT) < 0 || visit.compareTo(LONGEST_VISIT) > 0) {
            throw new IllegalArgumentException("a visit lasts 1 to 4 hours");
        }
        if (partySize < 1) {
            throw new IllegalArgumentException("a booking is for at least one guest");
        }
        if (items.size() > MAX_ITEMS) {
            throw new IllegalArgumentException("a booking holds at most " + MAX_ITEMS + " dishes");
        }
    }

    public boolean isFinished(Instant now) {
        return !status.isOpen() || now.isAfter(startsAt);
    }

    public void hideFromCustomer(Instant now) {
        if (!isFinished(now)) {
            throw new ConflictException("only a completed, declined or cancelled booking can be deleted");
        }
        this.hiddenByCustomer = true;
        this.updatedAt = now;
    }

    public void cancelByRestaurant(Instant now, String reason) {
        requireAnswerable(BookingStatus.ACCEPTED, "cancelled by the restaurant", now);
        this.reason = requiredReason(reason);
        this.status = BookingStatus.CANCELLED;
        this.updatedAt = now;
    }

    private void requireAnswerable(BookingStatus expected, String action, Instant now) {
        if (status != expected) {
            throw new ConflictException("this booking cannot be " + action + " from its current status");
        }
        requireNotStarted(now);
    }

    private void requireNotStarted(Instant now) {
        if (now.isAfter(startsAt)) {
            throw new BookingRuleViolation(BookingRuleViolationReason.PASSED, "the time of this booking has passed");
        }
    }

    private static String requiredReason(String reason) {
        var trimmed = reason.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_REASON_LENGTH) {
            throw new IllegalArgumentException("the reason must be 1 to " + MAX_REASON_LENGTH + " characters");
        }
        return trimmed;
    }

    private static @Nullable String normalizedNote(@Nullable String note) {
        if (note == null || note.isBlank()) {
            return null;
        }
        var trimmed = note.trim();
        if (trimmed.length() > MAX_NOTE_LENGTH) {
            throw new IllegalArgumentException("the note must be at most " + MAX_NOTE_LENGTH + " characters");
        }
        return trimmed;
    }

    public Money estimatedTotal() {
        return items.stream().map(BookingItem::lineTotal).reduce(Money::add).orElse(Money.zero(CurrencyCode.XOF));
    }

    public UUID id() {
        return id;
    }

    public UUID customerId() {
        return customerId;
    }

    public UUID businessId() {
        return businessId;
    }

    public UUID locationId() {
        return locationId;
    }

    public String locationName() {
        return locationName;
    }

    public String businessDisplayName() {
        return businessDisplayName;
    }

    public Instant startsAt() {
        return startsAt;
    }

    public Duration visit() {
        return visit;
    }

    public Instant endsAt() {
        return startsAt.plus(visit);
    }

    public int partySize() {
        return partySize;
    }

    public Occasion occasion() {
        return occasion;
    }

    public @Nullable String note() {
        return note;
    }

    public PhoneNumber contactPhone() {
        return contactPhone;
    }

    public List<BookingItem> items() {
        return items;
    }

    public BookingStatus status() {
        return status;
    }

    public @Nullable String reason() {
        return reason;
    }

    public @Nullable Instant respondedAt() {
        return respondedAt;
    }

    public boolean hiddenByCustomer() {
        return hiddenByCustomer;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
