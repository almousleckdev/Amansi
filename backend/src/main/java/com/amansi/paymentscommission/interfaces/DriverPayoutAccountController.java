package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.application.DriverPayoutAccountService;
import com.amansi.paymentscommission.application.PayoutAccountChangeService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/payout-account")
public class DriverPayoutAccountController {

    private final DriverPayoutAccountService service;
    private final PayoutAccountChangeService changes;

    public DriverPayoutAccountController(DriverPayoutAccountService service, PayoutAccountChangeService changes) {
        this.service = service;
        this.changes = changes;
    }

    @GetMapping
    public ResponseEntity<PayoutAccountResponse> get() {
        return service.of(currentDriverId())
            .map(account -> ResponseEntity.ok(PayoutAccountResponse.from(account)))
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    @PostMapping("/code")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void sendCode() {
        changes.sendVerificationCode(currentDriverId());
    }

    @PutMapping
    public PayoutAccountResponse save(@Valid @RequestBody PayoutAccountRequest request) {
        return PayoutAccountResponse.from(
            changes.change(currentDriverId(), request.accountReference(), request.verificationCode()));
    }

    private static UUID currentDriverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
