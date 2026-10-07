package com.amansi.cartordering.domain;

import java.time.Instant;

public record ArrivalEstimate(Instant earliest, Instant latest) {
}
