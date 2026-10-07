package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.application.PaymentService;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/orders/{orderId}/payment")
public class PaymentController {

    private final PaymentService service;

    private final @Nullable String publishableKey;

    public PaymentController(
            PaymentService service,
            @Value("${amansi.payments.stripe.publishable-key:}") String publishableKey) {
        this.service = service;
        this.publishableKey = publishableKey.isBlank() ? null : publishableKey;
    }

    @PostMapping
    public StartPaymentResponse start(@PathVariable UUID orderId) {
        return StartPaymentResponse.from(service.startPayment(currentCustomerId(), orderId), publishableKey);
    }

    @PostMapping("/confirm")
    public PaymentStatusResponse confirm(@PathVariable UUID orderId) {
        return PaymentStatusResponse.from(service.confirm(currentCustomerId(), orderId));
    }

    @GetMapping
    public PaymentStatusResponse status(@PathVariable UUID orderId) {
        return PaymentStatusResponse.from(service.get(currentCustomerId(), orderId));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
