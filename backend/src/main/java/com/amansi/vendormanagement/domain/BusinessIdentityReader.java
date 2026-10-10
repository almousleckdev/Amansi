package com.amansi.vendormanagement.domain;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

public interface BusinessIdentityReader {

    List<BusinessIdentity> identitiesOf(Collection<UUID> businessIds);
}
