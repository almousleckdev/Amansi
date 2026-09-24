package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.application.CustomerAdminService;
import com.amansi.customeridentity.application.CustomerAdminService.CustomerListPage;
import com.amansi.customeridentity.application.CustomerAdminService.CustomerSummary;
import com.amansi.customeridentity.domain.CustomerSignInMethod;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/customers")
public class CustomerAdminController {

    private final CustomerAdminService service;

    public CustomerAdminController(CustomerAdminService service) {
        this.service = service;
    }

    @GetMapping
    public CustomerListPage list(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) CustomerSignInMethod signInMethod,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.list(search, signInMethod, page, size);
    }

    @GetMapping("/{customerId}")
    public CustomerSummary detail(@PathVariable UUID customerId) {
        return service.detail(customerId);
    }
}
