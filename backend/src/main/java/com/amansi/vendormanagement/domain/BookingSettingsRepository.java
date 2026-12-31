package com.amansi.vendormanagement.domain;

import java.util.UUID;

public interface BookingSettingsRepository {

    BookingSettings findByLocation(UUID locationId);

    void save(Location location, BookingSettings settings);
}
