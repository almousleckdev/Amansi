package com.amansi.reviews.domain;

import java.util.UUID;

public interface ReviewDriverDataEraser {
    void eraseFor(UUID driverId);
}
