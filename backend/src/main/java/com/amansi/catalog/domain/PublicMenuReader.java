package com.amansi.catalog.domain;

import com.amansi.sharedkernel.TenantId;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

public interface PublicMenuReader {

    PublicMenuSnapshot readMenu(TenantId businessId);

    List<PublicDishSnapshot> readDishes(Collection<UUID> businessIds);

    List<PublicProductPreviewSnapshot> readPreviews(Collection<UUID> businessIds, int perBusiness);
}
