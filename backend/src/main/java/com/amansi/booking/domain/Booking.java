package com.amansi.booking.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

public final class Booking {

    public static final int MAX_NOTE_LENGTH = 500;
    public static final int MAX_REASON_LENGTH = 200;
    public static final int MAX_ITEMS = 20;
    public static final Duration SHORTEST_VISIT = Duration.ofHours(1);
    public static final Duration LONGEST_VISIT = Duration.ofHours(4);

    private final UUID id;
    private final @Nullable UUID customerId;
    private final @Nullable AddedGuest guest;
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
    private List<BookingExtra> extras;
    private final @Nullable UUID partyId;
    private final Instant createdAt;
    private BookingStatus status;
    private @Nullable String reason;
    private @Nullable Instant respondedAt;
    private boolean hiddenByCustomer;
    private final boolean unanswered;
    private @Nullable VisitOutcome outcome;
    private @Nullable Instant confirmedAt;
    private Instant updatedAt;

    private Booking(
            UUID id, @Nullable UUID customerId, @Nullable AddedGuest guest, UUID businessId, UUID locationId, String locationName,
            String businessDisplayName, Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note,
            PhoneNumber contactPhone, List<BookingItem> items, List<BookingExtra> extras, @Nullable UUID partyId, BookingStatus status, @Nullable String reason,
            @Nullable Instant respondedAt, boolean hiddenByCustomer, boolean unanswered, @Nullable VisitOutcome outcome,
            @Nullable Instant confirmedAt,
            Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.customerId = customerId;
        this.guest = guest;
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
        this.extras = List.copyOf(extras);
        this.partyId = partyId;
        this.status = status;
        this.reason = reason;
        this.respondedAt = respondedAt;
        this.hiddenByCustomer = hiddenByCustomer;
        this.unanswered = unanswered;
        this.outcome = outcome;
        this.confirmedAt = confirmedAt;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Booking request(
            UUID customerId, UUID businessId, UUID locationId, String locationName, String businessDisplayName,
            Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note, PhoneNumber contactPhone,
            List<BookingItem> items, List<BookingExtra> extras, Instant now) {
        requireValidDetails(visit, partySize, items);
        return new Booking(
            UUID.randomUUID(), customerId, null, businessId, locationId, locationName, businessDisplayName, startsAt,
            visit, partySize, occasion, normalizedNote(note), contactPhone, items, extras, null, BookingStatus.PENDING, null, null, false,
            false, null, null, now, now);
    }

    public static Booking addedByRestaurant(
            AddedGuest guest, UUID businessId, UUID locationId, String locationName, String businessDisplayName,
            Instant startsAt, Duration visit, int partySize, PhoneNumber contactPhone, Instant now) {
        requireValidDetails(visit, partySize, List.of());
        return new Booking(
            UUID.randomUUID(), null, guest, businessId, locationId, locationName, businessDisplayName, startsAt, visit,
            partySize, Occasion.OTHER, null, contactPhone, List.of(), List.of(), null, BookingStatus.ACCEPTED, null, now, false, false,
            null, null, now, now);
    }

    public static Booking agreed(PartyRequest party, PartyProposal proposal, Duration visit, Instant now) {
        var place = party.place();
        var wish = party.wish();
        requireValidDetails(visit, wish.partySize(), List.of());
        return new Booking(
            UUID.randomUUID(), party.customerId(), null, place.businessId(), place.locationId(), place.locationName(),
            place.businessName(), proposal.startsAt(), visit, wish.partySize(), wish.occasion(), wish.message(),
            wish.contactPhone(), List.of(), wish.extras(), party.id(), BookingStatus.ACCEPTED, null, now, false, false,
            null, null, now, now);
    }

    public static Booking reconstitute(
            UUID id, @Nullable UUID customerId, @Nullable AddedGuest guest, UUID businessId, UUID locationId, String locationName,
            String businessDisplayName, Instant startsAt, Duration visit, int partySize, Occasion occasion, @Nullable String note,
            PhoneNumber contactPhone, List<BookingItem> items, List<BookingExtra> extras, @Nullable UUID partyId, BookingStatus status, @Nullable String reason,
            @Nullable Instant respondedAt, boolean hiddenByCustomer, boolean unanswered, @Nullable VisitOutcome outcome,
            @Nullable Instant confirmedAt,
            Instant createdAt, Instant updatedAt) {
        return new Booking(
            id, customerId, guest, businessId, locationId, locationName, businessDisplayName, startsAt, visit, partySize,
            occasion, note, contactPhone, items, extras, partyId, status, reason, respondedAt, hiddenByCustomer, unanswered,
            outcome, confirmedAt, createdAt, updatedAt);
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
            PhoneNumber contactPhone, List<BookingItem> items, List<BookingExtra> extras) {
        requireNotStarted(now);
        requireOpen("changed");
        requireNotAParty();
        requireValidDetails(visit, partySize, items);
        this.startsAt = startsAt;
        this.visit = visit;
        this.partySize = partySize;
        this.occasion = occasion;
        this.note = normalizedNote(note);
        this.contactPhone = contactPhone;
        this.items = List.copyOf(items);
        this.extras = List.copyOf(extras);
        this.status = BookingStatus.PENDING;
        this.reason = null;
        this.respondedAt = null;
        this.confirmedAt = null;
        this.updatedAt = now;
    }

    public boolean confirmByCustomer(Instant now) {
        requireAnswerable(BookingStatus.ACCEPTED, "confirmed", now);
        if (confirmedAt != null) {
            return false;
        }
        this.confirmedAt = now;
        this.updatedAt = now;
        return true;
    }

    private void requireOpen(String action) {
        if (!status.isOpen()) {
            throw new ConflictException("this booking can no longer be " + action);
        }
    }

    private void requireNotAParty() {
        if (partyId != null) {
            throw new ConflictException("a party is changed with the restaurant", "BOOKING_IS_A_PARTY", Map.of());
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

    public void requireSeated(Instant now) {
        if (!keepsItsTable(now)) {
            throw new ConflictException("only an accepted booking that is not over has a table");
        }
    }

    public boolean keepsItsTable(Instant now) {
        return status == BookingStatus.ACCEPTED && now.isBefore(endsAt()) && (outcome == null || outcome.isStillThere());
    }

    public void markArrived(Instant now, UUID staffId, ZoneId zone) {
        requireAccepted();
        attendanceWindow(zone).requireArrivalAt(now);
        record(new VisitOutcome(Attendance.ARRIVED, now, staffId, null), now);
    }

    public boolean welcomesItsGuestAt(Instant now, ZoneId zone) {
        var window = attendanceWindow(zone);
        return status == BookingStatus.ACCEPTED && (outcome == null || outcome.isStillThere())
            && window.isOpenForArrivalAt(now) && !window.isOverAt(now);
    }

    public void markNoShow(Instant now, UUID staffId, ZoneId zone) {
        requireAccepted();
        attendanceWindow(zone).requireNoShowAt(now);
        record(new VisitOutcome(Attendance.NO_SHOW, now, staffId, null), now);
    }

    public void clearAttendance(Instant now, ZoneId zone) {
        requireAccepted();
        attendanceWindow(zone).requireSameDay(now);
        record(null, now);
    }

    public void leave(Instant now) {
        if (outcome == null || !outcome.isStillThere()) {
            throw new ConflictException("only a guest who arrived and is still there can leave");
        }
        record(outcome.leaving(now), now);
    }

    public List<AttendanceAction> attendanceActionsAt(Instant now, ZoneId zone) {
        var window = attendanceWindow(zone);
        if (status != BookingStatus.ACCEPTED || window.isOverAt(now)) {
            return List.of();
        }
        var actions = new ArrayList<AttendanceAction>();
        var arrived = outcome != null && outcome.attendance() == Attendance.ARRIVED;
        if (!arrived && window.isOpenForArrivalAt(now)) {
            actions.add(AttendanceAction.ARRIVED);
        }
        if (outcome == null && window.isOpenForNoShowAt(now)) {
            actions.add(AttendanceAction.NO_SHOW);
        }
        if (outcome != null) {
            if (outcome.isStillThere()) {
                actions.add(AttendanceAction.LEFT);
            }
            actions.add(AttendanceAction.CLEAR);
        }
        return List.copyOf(actions);
    }

    private void record(@Nullable VisitOutcome newOutcome, Instant now) {
        this.outcome = newOutcome;
        this.updatedAt = now;
    }

    private void requireAccepted() {
        if (status != BookingStatus.ACCEPTED) {
            throw new ConflictException("only an accepted booking has an attendance");
        }
    }

    private AttendanceWindow attendanceWindow(ZoneId zone) {
        return new AttendanceWindow(startsAt, endsAt(), zone);
    }

    private void requireAnswerable(BookingStatus expected, String action, Instant now) {
        if (status != expected) {
            throw new ConflictException("this booking cannot be " + action + " from its current status");
        }
        requireNotStarted(now);
    }

    private void requireNotStarted(Instant now) {
        if (outcome != null) {
            throw new ConflictException("the guest of this booking was already recorded");
        }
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

    public @Nullable UUID customerId() {
        return customerId;
    }

    public @Nullable AddedGuest guest() {
        return guest;
    }

    public boolean asksForTheSameAs(Booking recorded) {
        return Objects.equals(guest, recorded.guest) && locationId.equals(recorded.locationId)
            && startsAt.equals(recorded.startsAt) && partySize == recorded.partySize
            && contactPhone.equals(recorded.contactPhone);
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

    public List<BookingExtra> extras() {
        return extras;
    }

    public @Nullable UUID partyId() {
        return partyId;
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

    public boolean unanswered() {
        return unanswered;
    }

    public @Nullable VisitOutcome outcome() {
        return outcome;
    }

    public @Nullable Instant confirmedAt() {
        return confirmedAt;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
