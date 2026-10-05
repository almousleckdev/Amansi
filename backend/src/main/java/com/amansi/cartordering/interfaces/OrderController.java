package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.OrderService;
import com.amansi.cartordering.domain.Order;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.Duration;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/orders")
public class OrderController {

    private static final int MAX_PAGE_SIZE = 50;

    private final OrderService service;
    private final Duration paymentWindow;

    public OrderController(
            OrderService service, @Value("${amansi.orders.payment-expiry-minutes:15}") long paymentExpiryMinutes) {
        this.service = service;
        this.paymentWindow = Duration.ofMinutes(paymentExpiryMinutes);
    }

    private OrderResponse respond(Order order) {
        return OrderResponse.from(order, paymentWindow);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public OrderResponse place(@Valid @RequestBody CheckoutRequest request) {
        return respond(service.place(currentCustomerId(), request.toChoice(), request.requiredExpectedTotal()));
    }

    @GetMapping
    public Page<OrderResponse> list(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(currentCustomerId(), PageRequest.of(page, size, MAX_PAGE_SIZE)).map(this::respond);
    }

    @GetMapping("/{orderId}")
    public OrderResponse get(@PathVariable UUID orderId) {
        var order = service.get(currentCustomerId(), orderId);
        return OrderResponse.from(order, paymentWindow, service.restaurantOf(order).orElse(null));
    }

    @PostMapping("/{orderId}/cancel")
    public OrderResponse cancel(@PathVariable UUID orderId) {
        return respond(service.cancel(currentCustomerId(), orderId));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
