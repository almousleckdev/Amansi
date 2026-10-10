package com.amansi.cartordering.domain;

import java.util.UUID;

public interface OrderCustomerDataEraser {
    void eraseFor(UUID customerId);
}
