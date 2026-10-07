package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.PaymentConfigurationService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/admin/settings/payment")
public class AdminPaymentConfigurationController {

    private final PaymentConfigurationService service;

    public AdminPaymentConfigurationController(PaymentConfigurationService service) {
        this.service = service;
    }

    @GetMapping
    public PaymentConfigurationResponse status() {
        return PaymentConfigurationResponse.from(service.status());
    }
}
