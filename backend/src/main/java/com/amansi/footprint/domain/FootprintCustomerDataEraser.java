package com.amansi.footprint.domain;

import java.util.UUID;

public interface FootprintCustomerDataEraser {
    void eraseFor(UUID customerId);
}
