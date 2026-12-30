package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.application.DriverWithdrawalService;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/withdrawals")
public class DriverWithdrawalController {

    private static final int MAX_PAGE_SIZE = 50;

    private final DriverWithdrawalService service;

    public DriverWithdrawalController(DriverWithdrawalService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DriverWithdrawalResponse request(@Valid @RequestBody WithdrawalRequest request) {
        return DriverWithdrawalResponse.from(service.request(currentDriverId(), request.amountMinorUnits(), request.requestId()));
    }

    @GetMapping
    public Page<DriverWithdrawalResponse> history(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.historyOf(currentDriverId(), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(DriverWithdrawalResponse::from);
    }

    private static UUID currentDriverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
