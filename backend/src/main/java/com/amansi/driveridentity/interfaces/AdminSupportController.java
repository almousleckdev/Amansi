package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.AdminSupportService;
import com.amansi.driveridentity.domain.SupportRequestStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/driver-support-requests")
public class AdminSupportController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminSupportService service;

    public AdminSupportController(AdminSupportService service) {
        this.service = service;
    }

    @GetMapping
    public Page<AdminSupportRequestResponse> list(
            @RequestParam(required = false, defaultValue = "") Set<SupportRequestStatus> status,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(status, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(AdminSupportRequestResponse::from);
    }

    @PostMapping("/{requestId}/resolve")
    public AdminSupportRequestResponse resolve(@PathVariable UUID requestId) {
        return AdminSupportRequestResponse.from(service.resolve(requestId));
    }
}
