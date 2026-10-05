package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.application.DriverPayoutAccountService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/payout-account")
public class DriverPayoutAccountController {

    private final DriverPayoutAccountService service;

    public DriverPayoutAccountController(DriverPayoutAccountService service) {
        this.service = service;
    }

    @GetMapping
    public ResponseEntity<PayoutAccountResponse> get() {
        return service.of(currentDriverId())
            .map(account -> ResponseEntity.ok(PayoutAccountResponse.from(account)))
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    @PutMapping
    public PayoutAccountResponse save(@Valid @RequestBody PayoutAccountRequest request) {
        return PayoutAccountResponse.from(service.save(currentDriverId(), request.accountReference()));
    }

    private static UUID currentDriverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
