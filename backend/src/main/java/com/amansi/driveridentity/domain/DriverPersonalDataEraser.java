package com.amansi.driveridentity.domain;

import java.util.UUID;

public interface DriverPersonalDataEraser {
    void eraseFor(UUID driverId);
}
