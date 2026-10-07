package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.OrderService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/checkout")
public class CheckoutController {

    private final OrderService service;

    public CheckoutController(OrderService service) {
        this.service = service;
    }

    @PostMapping("/quote")
    public CheckoutQuoteResponse quote(@Valid @RequestBody CheckoutRequest request) {
        return CheckoutQuoteResponse.from(service.quote(currentCustomerId(), request.toChoice(), request.codes()));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
