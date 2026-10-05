package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;

import java.time.Instant;

public record DriverPosition(GeoPoint point, Instant reportedAt) {
}
