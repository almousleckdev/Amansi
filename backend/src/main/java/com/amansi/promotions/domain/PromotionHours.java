package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.time.DayOfWeek;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.Collections;
import java.util.Set;
import java.util.TreeSet;

public record PromotionHours(Set<DayOfWeek> days, @Nullable LocalTime from, @Nullable LocalTime until) {

    public PromotionHours {
        if (days.isEmpty()) {
            throw new IllegalArgumentException("choose at least one day");
        }
        if ((from == null) != (until == null)) {
            throw new IllegalArgumentException("give both a first and a last hour, or none for the whole day");
        }
        if (from != null && from.equals(until)) {
            throw new IllegalArgumentException("the first and the last hour must differ");
        }
        days = Collections.unmodifiableSet(new TreeSet<>(days));
    }

    public boolean includes(LocalDateTime moment) {
        var today = days.contains(moment.getDayOfWeek());
        if (from == null || until == null) {
            return today;
        }
        var time = moment.toLocalTime();
        if (from.isBefore(until)) {
            return today && !time.isBefore(from) && time.isBefore(until);
        }
        var sinceYesterday = days.contains(moment.getDayOfWeek().minus(1));
        return today && !time.isBefore(from) || sinceYesterday && time.isBefore(until);
    }
}
