package com.amansi.booking.domain;

import java.util.List;
import java.util.UUID;

public interface ExtraOfferRepository {

    List<ExtraOffer> of(UUID locationId);

    void replace(UUID businessId, UUID locationId, List<ExtraOffer> offers);
}
