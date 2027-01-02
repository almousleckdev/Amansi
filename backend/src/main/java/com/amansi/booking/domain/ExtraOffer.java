package com.amansi.booking.domain;

import com.amansi.sharedkernel.Money;

import java.time.LocalDate;
import java.util.UUID;

public record ExtraOffer(UUID id, String name, Money price, int daysAhead) {

    public static final int MOST = 10;
    public static final int MAX_NAME_LENGTH = 60;
    public static final int MOST_DAYS_AHEAD = 14;

    public ExtraOffer {
        name = name.strip();
        if (name.isEmpty() || name.length() > MAX_NAME_LENGTH) {
            throw new IllegalArgumentException("the name of an extra is 1 to " + MAX_NAME_LENGTH + " characters");
        }
        if (price.amountMinorUnits() < 0) {
            throw new IllegalArgumentException("the price of an extra cannot be negative");
        }
        if (daysAhead < 0 || daysAhead > MOST_DAYS_AHEAD) {
            throw new IllegalArgumentException("an extra is asked for 0 to " + MOST_DAYS_AHEAD + " days ahead");
        }
    }

    public boolean canStillBeAskedFor(LocalDate day, LocalDate today) {
        return !day.isBefore(today.plusDays(daysAhead));
    }

    public BookingExtra chosen() {
        return new BookingExtra(id, name, price);
    }
}
