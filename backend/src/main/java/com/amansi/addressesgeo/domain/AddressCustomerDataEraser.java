package com.amansi.addressesgeo.domain;

import java.util.UUID;

public interface AddressCustomerDataEraser {
    void eraseFor(UUID customerId);
}
