package com.amansi.driveridentity.domain;

import java.util.UUID;

public interface DriverDuplicateRepository {

    boolean nationalIdUsedByAnother(UUID accountId, String nationalIdNumber);

    boolean plateUsedByAnother(UUID accountId, String plateNumber);
}
