package com.amansi.vendormanagement.application;

import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.ServiceAreaFilter;
import com.amansi.vendormanagement.domain.ServiceAreaRepository;
import com.amansi.vendormanagement.domain.ServiceAreaView;
import org.springframework.stereotype.Service;

@Service
public class ServiceAreaService {

    private final ServiceAreaRepository repository;

    public ServiceAreaService(ServiceAreaRepository repository) {
        this.repository = repository;
    }

    @RequiresPermission(Permission.BUSINESS_READ)
    public Page<ServiceAreaView> search(ServiceAreaFilter filter, PageRequest pageRequest) {
        return repository.search(filter, pageRequest);
    }
}
