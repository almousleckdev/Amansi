package com.amansi.deliverydispatch.domain;

import java.util.UUID;

public interface DeliveryPartyDirectory {

    DeliveryPartyPictures picturesOf(UUID businessId, UUID customerId);
}
