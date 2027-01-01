package com.amansi.vendormanagement.domain;

import java.util.UUID;

public interface TableServiceRepository {

    boolean isOrderingEnabled(UUID locationId);

    void setOrderingEnabled(Location location, boolean enabled);
}
