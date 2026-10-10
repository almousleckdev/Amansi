package com.amansi.deliverydispatch.domain;

import java.util.UUID;

public interface DeliveryCustomerDataEraser {
    void eraseFor(UUID customerId);
}
