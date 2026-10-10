package com.amansi.cartordering.domain;

import java.util.UUID;

public interface OrderCustomerActivityReader {
    boolean hasOpenWork(UUID customerId);
}
