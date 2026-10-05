package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DriverHistoryEntry;

public record DriverHistoryView(DriverHistoryEntry entry, TravelLeg delivery) {
}
