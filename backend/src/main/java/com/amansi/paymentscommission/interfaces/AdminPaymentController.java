package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.PaymentAdminService;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/payments")
public class AdminPaymentController {

    private static final int MAX_PAGE_SIZE = 100;

    private final PaymentAdminService service;

    public AdminPaymentController(PaymentAdminService service) {
        this.service = service;
    }

    @GetMapping
    public Page<AdminPaymentResponse> list(
            @RequestParam PaymentStatus status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.listByStatus(status, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(AdminPaymentResponse::from);
    }

    @PostMapping("/{paymentId}/refund")
    public AdminPaymentResponse retryRefund(@PathVariable UUID paymentId) {
        return AdminPaymentResponse.from(service.retryRefund(paymentId));
    }
}
