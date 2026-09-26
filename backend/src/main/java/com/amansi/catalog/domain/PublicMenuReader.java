package com.amansi.catalog.domain;

import com.amansi.sharedkernel.TenantId;

public interface PublicMenuReader {

    PublicMenuSnapshot readMenu(TenantId businessId);
}
