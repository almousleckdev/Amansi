package com.amansi.reviews.domain;

import java.util.UUID;

public interface ReviewCustomerDataEraser {
    void eraseFor(UUID customerId);
}
