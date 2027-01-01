package com.amansi.vendormanagement.domain;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

public interface BookingSettingsRepository {

    BookingSettings findByLocation(UUID locationId);

    Map<UUID, BookingSettings> findByLocations(Collection<UUID> locationIds);

    void save(Location location, BookingSettings settings);
}
