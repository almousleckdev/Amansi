package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.application.DriverCard;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

@Service
public class VendorDeliveryService {

    private final DeliveryTaskRepository tasks;
    private final DriverCardQueryService drivers;

    public VendorDeliveryService(DeliveryTaskRepository tasks, DriverCardQueryService drivers) {
        this.tasks = tasks;
        this.drivers = drivers;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public Page<VendorDeliveryView> list(PageRequest pageRequest) {
        var businessId = TenantContext.current().orElseThrow(MissingTenantContextException::new).value();
        return tasks.findByBusiness(businessId, pageRequest).map(task -> new VendorDeliveryView(task, firstNameOf(task.driverId())));
    }

    private @Nullable String firstNameOf(@Nullable UUID driverId) {
        if (driverId == null) {
            return null;
        }
        return drivers.find(driverId).map(DriverCard::firstName).filter(name -> !name.isBlank()).orElse(null);
    }
}
