package com.amansi.deliverydispatch.application;

import java.time.Instant;

public record ArrivalWindow(Instant earliest, Instant latest) {
}
