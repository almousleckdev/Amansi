package com.amansi.deliverydispatch.domain;

import java.util.UUID;

public record NearbyDriver(UUID driverId, long distanceMeters) {
}
