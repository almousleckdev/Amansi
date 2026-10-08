package com.amansi.deliverydispatch.infrastructure;

import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.deliverydispatch.domain.DeliveryPartyDirectory;
import com.amansi.deliverydispatch.domain.DeliveryPartyPictures;
import com.amansi.vendormanagement.application.BusinessIdentityQuery;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.UUID;

@Component
class DeliveryPartyDirectoryAdapter implements DeliveryPartyDirectory {

    private final BusinessIdentityQuery businesses;
    private final CustomerProfileService customers;

    DeliveryPartyDirectoryAdapter(BusinessIdentityQuery businesses, CustomerProfileService customers) {
        this.businesses = businesses;
        this.customers = customers;
    }

    @Override
    public DeliveryPartyPictures picturesOf(UUID businessId, UUID customerId) {
        var business = businesses.identitiesOf(List.of(businessId)).get(businessId);
        var customer = customers.summariesOf(List.of(customerId)).get(customerId);
        return new DeliveryPartyPictures(
            business == null ? null : business.logoUrl(), customer == null ? null : customer.avatarUrl());
    }
}
