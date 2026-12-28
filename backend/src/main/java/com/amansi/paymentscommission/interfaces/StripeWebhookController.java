package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.WebhookService;
import com.amansi.paymentscommission.domain.InvalidWebhookException;
import com.amansi.platform.api.BoundedBody;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;

@RestController
@RequestMapping("/api/v1/payments/webhooks")
public class StripeWebhookController {

    static final int MAX_BODY_BYTES = 64 * 1024;

    private static final String INVALID_SIGNATURE = "invalid webhook signature";

    private final WebhookService service;

    public StripeWebhookController(WebhookService service) {
        this.service = service;
    }

    @PostMapping("/stripe")
    @ResponseStatus(HttpStatus.OK)
    public void receive(
            HttpServletRequest request, @RequestHeader(value = "Stripe-Signature", required = false) String signature)
            throws IOException {
        var rawBody = BoundedBody.read(request, MAX_BODY_BYTES);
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
