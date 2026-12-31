package com.amansi.booking.application;

import com.amansi.booking.domain.SeatCountPlan;
import com.amansi.booking.domain.SeatingPlan;
import com.amansi.booking.domain.SeatingTable;
import com.amansi.booking.domain.TablePlan;
import com.amansi.vendormanagement.application.LocationSeating;

final class SeatingPlans {

    private SeatingPlans() {
    }

    static SeatingPlan of(LocationSeating seating) {
        if (!seating.usesTables()) {
            return new SeatCountPlan(seating.seatCount());
        }
        return new TablePlan(seating.tables().stream()
            .map(table -> new SeatingTable(table.id(), table.number(), table.seats()))
            .toList());
    }
}
