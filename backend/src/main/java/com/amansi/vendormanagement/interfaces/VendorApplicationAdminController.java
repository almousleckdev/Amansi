package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.VendorApplicationReviewService;
import com.amansi.vendormanagement.application.VendorApplicationReviewService.VendorApplicationDetail;
import com.amansi.vendormanagement.application.VendorApplicationReviewService.VendorApplicationSummary;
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

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/vendors")
public class VendorApplicationAdminController {

    private final VendorApplicationReviewService service;

    public VendorApplicationAdminController(VendorApplicationReviewService service) {
        this.service = service;
    }

    @GetMapping
    public List<VendorApplicationSummary> list(@RequestParam(defaultValue = "false") boolean includeDeleted) {
        return service.list(includeDeleted);
    }

    @GetMapping("/{businessId}")
    public VendorApplicationDetail detail(@PathVariable UUID businessId) {
        return service.detail(businessId);
    }

    @PostMapping("/{businessId}/approve")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void approve(@PathVariable UUID businessId) {
        service.approve(businessId);
    }

    @PostMapping("/{businessId}/reject")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reject(@PathVariable UUID businessId, @Valid @RequestBody ReasonRequest request) {
        service.reject(businessId, request.reason());
    }

    @PostMapping("/{businessId}/suspend")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void suspend(@PathVariable UUID businessId, @Valid @RequestBody ReasonRequest request) {
        service.suspend(businessId, request.reason());
    }

    @PostMapping("/{businessId}/reactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reactivate(@PathVariable UUID businessId) {
        service.reactivate(businessId);
    }

    @PostMapping("/{businessId}/deactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deactivate(@PathVariable UUID businessId, @Valid @RequestBody ReasonRequest request) {
        service.deactivate(businessId, request.reason());
    }

    @PostMapping("/{businessId}/delete")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID businessId, @Valid @RequestBody ReasonRequest request) {
        service.delete(businessId, request.reason());
    }

    public record ReasonRequest(@NotBlank @Size(max = 1000) String reason) {
    }
}
