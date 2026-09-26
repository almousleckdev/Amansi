package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.WebhookService;
import com.amansi.paymentscommission.domain.InvalidWebhookException;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/payments/webhooks")
public class StripeWebhookController {

    private static final String INVALID_SIGNATURE = "invalid webhook signature";

    private final WebhookService service;

    public StripeWebhookController(WebhookService service) {
        this.service = service;
    }

    @PostMapping("/stripe")
    @ResponseStatus(HttpStatus.OK)
    public void receive(
            @RequestBody byte[] rawBody, @RequestHeader(value = "Stripe-Signature", required = false) String signature) {
        if (signature == null || signature.isBlank()) {
            throw new IllegalArgumentException(INVALID_SIGNATURE);
        }
        try {
            service.handle(rawBody, signature);
        } catch (InvalidWebhookException invalid) {
            throw new IllegalArgumentException(INVALID_SIGNATURE);
        }
    }
}
