package com.amansi.vendormanagement.interfaces;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.SubscriptionService;
import com.amansi.vendormanagement.domain.SubscriptionFilter;
import com.amansi.vendormanagement.domain.SubscriptionStatus;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/subscriptions")
public class AdminSubscriptionController {

    private static final int MAX_PAGE_SIZE = 100;

    private final SubscriptionService service;

    public AdminSubscriptionController(SubscriptionService service) {
        this.service = service;
    }

    @GetMapping
    public Page<SubscriptionResponse> list(
            @RequestParam(required = false) @Nullable SubscriptionStatus status,
            @RequestParam(required = false) @Nullable String search,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(new SubscriptionFilter(status, search), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(SubscriptionResponse::from);
    }

    @GetMapping("/policy")
    public SubscriptionPolicyResponse policy() {
        return SubscriptionPolicyResponse.from(service.policy());
    }

    @GetMapping("/{businessId}")
    public SubscriptionDetailResponse detail(@PathVariable UUID businessId) {
        return SubscriptionDetailResponse.from(service.detail(businessId));
    }

    @PostMapping("/{businessId}/payments")
    public SubscriptionDetailResponse recordPayment(
            @PathVariable UUID businessId, @Valid @RequestBody RecordSubscriptionPaymentRequest request) {
        return SubscriptionDetailResponse.from(
            service.recordPayment(businessId, request.months(), request.reference(), request.requestId()));
    }
}
