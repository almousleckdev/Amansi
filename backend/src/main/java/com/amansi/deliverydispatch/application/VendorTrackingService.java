package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.TrackingAudience;
import com.amansi.deliverydispatch.domain.TrackingVisibility;
import com.amansi.driveridentity.application.DriverCard;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class VendorTrackingService {

    private final DeliveryTaskRepository tasks;
    private final DriverLocationStore locations;
    private final DriverCardQueryService drivers;

    public VendorTrackingService(DeliveryTaskRepository tasks, DriverLocationStore locations, DriverCardQueryService drivers) {
        this.tasks = tasks;
        this.locations = locations;
        this.drivers = drivers;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public VendorTrackingView trackingOf(UUID orderId) {
        var businessId = TenantContext.current().orElseThrow(MissingTenantContextException::new).value();
        var task = tasks.findByOrderId(orderId)
            .filter(found -> TrackingVisibility.mayFollow(TrackingAudience.VENDOR, businessId, found))
            .orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
        var driverId = task.driverId();
        var firstName = drivers.find(driverId).map(DriverCard::firstName).filter(name -> !name.isBlank()).orElse(null);
        return new VendorTrackingView(task, firstName, locations.positionOf(driverId).orElse(null));
    }
}
