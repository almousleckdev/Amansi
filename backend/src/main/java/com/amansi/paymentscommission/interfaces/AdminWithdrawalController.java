package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.AdminWithdrawalService;
import com.amansi.paymentscommission.domain.WithdrawalStatus;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/driver-withdrawals")
public class AdminWithdrawalController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminWithdrawalService service;

    public AdminWithdrawalController(AdminWithdrawalService service) {
        this.service = service;
    }

    @GetMapping
    public Page<AdminWithdrawalResponse> list(
            @RequestParam(required = false, defaultValue = "") Set<WithdrawalStatus> status,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(status, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(AdminWithdrawalResponse::from);
    }

    @PostMapping("/{withdrawalId}/pay")
    public AdminWithdrawalResponse pay(@PathVariable UUID withdrawalId) {
        return AdminWithdrawalResponse.from(service.markPaid(withdrawalId));
    }

    @PostMapping("/{withdrawalId}/reject")
    public AdminWithdrawalResponse reject(@PathVariable UUID withdrawalId, @Valid @RequestBody ReasonRequest request) {
        return AdminWithdrawalResponse.from(service.reject(withdrawalId, request.reason()));
    }
}
