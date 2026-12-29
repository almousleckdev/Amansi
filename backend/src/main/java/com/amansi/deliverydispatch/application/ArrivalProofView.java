package com.amansi.deliverydispatch.application;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record ArrivalProofView(@Nullable String photoUrl, @Nullable Long distanceMeters, Instant recordedAt) {
}
