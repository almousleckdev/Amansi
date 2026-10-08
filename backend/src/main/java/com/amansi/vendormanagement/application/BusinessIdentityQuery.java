package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.BusinessIdentity;
import com.amansi.vendormanagement.domain.BusinessIdentityReader;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@NamedInterface
@Service
public class BusinessIdentityQuery {

    private final BusinessIdentityReader reader;

    public BusinessIdentityQuery(BusinessIdentityReader reader) {
        this.reader = reader;
    }

    @Transactional(readOnly = true)
    public Map<UUID, BusinessIdentityView> identitiesOf(Collection<UUID> businessIds) {
        if (businessIds.isEmpty()) {
            return Map.of();
        }
        return reader.identitiesOf(businessIds).stream().collect(Collectors.toMap(
            BusinessIdentity::businessId, identity -> new BusinessIdentityView(identity.displayName(), identity.logoUrl())));
    }
}
