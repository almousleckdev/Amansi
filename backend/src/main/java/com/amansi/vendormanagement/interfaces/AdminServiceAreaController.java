package com.amansi.vendormanagement.interfaces;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.ServiceAreaService;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.ServiceAreaFilter;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/admin/service-areas")
public class AdminServiceAreaController {

    private static final int MAX_PAGE_SIZE = 100;

    private final ServiceAreaService service;

    public AdminServiceAreaController(ServiceAreaService service) {
        this.service = service;
    }

    @GetMapping
    public Page<ServiceAreaResponse> search(
            @RequestParam(required = false) @Nullable LocationStatus status,
            @RequestParam(required = false) @Nullable String search,
            @RequestParam(required = false) @Nullable Integer minRadiusMeters,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.search(new ServiceAreaFilter(status, search, minRadiusMeters), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(ServiceAreaResponse::from);
    }
}
