package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

public record Feast(
    UUID id,
    @Nullable String code,
    String name,
    @Nullable LocalDate startsOn,
    @Nullable LocalDate endsOn,
    @Nullable UUID confirmedBy,
    @Nullable Instant confirmedAt) {

    private static final int MAX_NAME = 60;

    public Feast {
        name = name.trim();
        if (name.isEmpty() || name.length() > MAX_NAME) {
            throw new IllegalArgumentException("the name must be 1 to 60 characters");
        }
        if ((startsOn == null) != (endsOn == null)) {
            throw new IllegalArgumentException("give both dates, or none");
        }
        if (startsOn != null && endsOn.isBefore(startsOn)) {
            throw new IllegalArgumentException("the feast must not end before it starts");
        }
    }

    public static Feast add(String name, @Nullable LocalDate startsOn, @Nullable LocalDate endsOn, UUID adminId, Instant now) {
        return dated(UUID.randomUUID(), null, name, startsOn, endsOn, adminId, now);
    }

    public Feast change(String newName, @Nullable LocalDate newStart, @Nullable LocalDate newEnd, UUID adminId, Instant now) {
        return dated(id, code, newName, newStart, newEnd, adminId, now);
    }

    public boolean isOverOn(LocalDate day) {
        return endsOn != null && endsOn.isBefore(day);
    }

    private static Feast dated(
            UUID id, @Nullable String code, String name, @Nullable LocalDate startsOn, @Nullable LocalDate endsOn, UUID adminId, Instant now) {
        var confirmed = startsOn != null;
        return new Feast(id, code, name, startsOn, endsOn, confirmed ? adminId : null, confirmed ? now : null);
    }
}
