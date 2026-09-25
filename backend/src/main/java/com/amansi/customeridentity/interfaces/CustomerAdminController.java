package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.application.CustomerAdminService;
import com.amansi.customeridentity.application.CustomerAdminService.CustomerListPage;
import com.amansi.customeridentity.application.CustomerAdminService.CustomerSummary;
import com.amansi.customeridentity.domain.CustomerAccountStatus;
import com.amansi.customeridentity.domain.CustomerSignInMethod;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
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
            @RequestParam(required = false) CustomerAccountStatus status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.list(search, signInMethod, status, page, size);
    }

    @GetMapping("/{customerId}")
    public CustomerSummary detail(@PathVariable UUID customerId) {
        return service.detail(customerId);
    }

    @PostMapping("/{customerId}/block")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void block(@PathVariable UUID customerId, @Valid @RequestBody ReasonRequest request) {
        service.block(customerId, request.reason());
    }

    @PostMapping("/{customerId}/unblock")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void unblock(@PathVariable UUID customerId) {
        service.unblock(customerId);
    }

    @PostMapping("/{customerId}/delete")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID customerId, @Valid @RequestBody ReasonRequest request) {
        service.delete(customerId, request.reason());
    }

    public record ReasonRequest(@NotBlank @Size(max = 1000) String reason) {
    }
}
