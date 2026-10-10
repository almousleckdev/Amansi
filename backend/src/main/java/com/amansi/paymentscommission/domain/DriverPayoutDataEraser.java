package com.amansi.paymentscommission.domain;

import java.util.UUID;

public interface DriverPayoutDataEraser {
    void eraseFor(UUID driverId);
}
