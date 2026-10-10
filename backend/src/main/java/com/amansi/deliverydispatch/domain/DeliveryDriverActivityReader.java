package com.amansi.deliverydispatch.domain;

import java.util.UUID;

public interface DeliveryDriverActivityReader {
    boolean hasOpenWork(UUID driverId);
}
