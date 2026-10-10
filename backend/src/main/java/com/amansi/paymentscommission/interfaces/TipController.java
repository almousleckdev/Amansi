package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.application.TipService;
import com.amansi.paymentscommission.domain.TipPolicy;
import com.amansi.sharedkernel.Money;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/orders/{orderId}/tip")
public class TipController {

    private final TipService service;
    private final @Nullable String publishableKey;

    public TipController(
            TipService service, @Value("${amansi.payments.stripe.publishable-key:}") String publishableKey) {
        this.service = service;
        this.publishableKey = publishableKey.isBlank() ? null : publishableKey;
    }

    @GetMapping
    public OrderTipStatusResponse status(@PathVariable UUID orderId) {
        return OrderTipStatusResponse.from(service.statusOf(currentCustomerId(), orderId));
    }

    @PostMapping
    public StartTipResponse start(@PathVariable UUID orderId, @Valid @RequestBody TipRequest request) {
        var amount = Money.of(request.amountMinorUnits(), TipPolicy.CURRENCY);
        return StartTipResponse.from(service.start(currentCustomerId(), orderId, amount), publishableKey);
    }

    @PostMapping("/confirm")
    public TipResponse confirm(@PathVariable UUID orderId) {
        return TipResponse.from(service.confirm(currentCustomerId(), orderId));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
