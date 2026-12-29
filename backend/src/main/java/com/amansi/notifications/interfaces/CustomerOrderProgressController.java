package com.amansi.notifications.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.notifications.application.OrderProgressService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/order-progress")
public class CustomerOrderProgressController {

    private final OrderProgressService service;

    CustomerOrderProgressController(OrderProgressService service) {
        this.service = service;
    }

    @GetMapping("/{orderId}")
    public OrderProgressResponse progress(
            @PathVariable UUID orderId, @RequestParam(defaultValue = "fr") String language) {
        return OrderProgressResponse.from(service.cardOf(currentCustomerId(), orderId, language));
    }

    @PutMapping("/iphone")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void registerIphone(@Valid @RequestBody AppleActivityTokenRequest request) {
        service.registerDevice(currentCustomerId(), request.toToken());
    }

    @PutMapping("/{orderId}/iphone")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void registerActivity(@PathVariable UUID orderId, @Valid @RequestBody AppleActivityTokenRequest request) {
        service.registerActivity(currentCustomerId(), orderId, request.toToken());
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
