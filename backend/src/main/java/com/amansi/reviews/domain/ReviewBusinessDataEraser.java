package com.amansi.reviews.domain;

import java.util.UUID;

public interface ReviewBusinessDataEraser {
    void eraseFor(UUID businessId);
}
