package com.amansi.booking.application;

import com.amansi.booking.domain.TableWatch;

import java.time.LocalDate;
import java.util.UUID;

record TableWish(UUID locationId, LocalDate day, int partySize) {

    static TableWish of(TableWatch watch) {
        return new TableWish(watch.locationId(), watch.day(), watch.partySize());
    }
}
