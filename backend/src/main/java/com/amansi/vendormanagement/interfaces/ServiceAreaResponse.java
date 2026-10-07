package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.ServiceAreaView;

import java.util.UUID;

public record ServiceAreaResponse(
    UUID locationId,
    UUID businessId,
    String businessName,
    String locationName,
    String city,
    String province,
    String address,
    LocationStatus status,
    int deliveryRadiusMeters) {

    static ServiceAreaResponse from(ServiceAreaView view) {
        return new ServiceAreaResponse(
            view.locationId(), view.businessId(), view.businessName(), view.locationName(), view.city(), view.province(),
            view.address(), view.status(), view.deliveryRadiusMeters());
    }
}
