package com.amansi.booking.domain;

import java.util.UUID;

public record PartyPlace(UUID businessId, UUID locationId, String businessName, String locationName) {
}
