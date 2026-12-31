package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.OrderService;
import com.amansi.cartordering.domain.ArrivalEstimator;
import com.amansi.cartordering.domain.Order;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.PublicLocation;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/orders")
public class OrderController {

    private static final int MAX_PAGE_SIZE = 50;

    private final OrderService service;
    private final Duration paymentWindow;
    private final ArrivalEstimator arrivals;
    private final Clock clock;

    public OrderController(
            OrderService service, ArrivalEstimator arrivals, Clock clock,
            @Value("${amansi.orders.payment-expiry-minutes:15}") long paymentExpiryMinutes) {
        this.service = service;
        this.arrivals = arrivals;
        this.clock = clock;
        this.paymentWindow = Duration.ofMinutes(paymentExpiryMinutes);
    }

    private OrderResponse respond(Order order) {
        return respond(order, null);
    }

    private OrderResponse respond(Order order, @Nullable PublicLocation restaurant) {
        return OrderResponse.from(
            order, paymentWindow, restaurant, arrivals.estimate(order, clock.instant()).orElse(null));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public OrderResponse place(@Valid @RequestBody CheckoutRequest request) {
        return respond(service.place(
            currentCustomerId(), request.toChoice(), request.codes(), request.requiredExpectedTotal(), request.requestId()));
    }

    @GetMapping
    public Page<OrderResponse> list(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "false") boolean includeRemoved) {
        var pageRequest = PageRequest.of(page, size, MAX_PAGE_SIZE);
        var orders = includeRemoved
            ? service.listIncludingRemoved(currentCustomerId(), pageRequest)
            : service.list(currentCustomerId(), pageRequest);
        return orders.map(this::respond);
    }

    @DeleteMapping("/{orderId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeFromHistory(@PathVariable UUID orderId) {
        service.removeFromHistory(currentCustomerId(), orderId);
    }

    @GetMapping("/{orderId}")
    public OrderResponse get(@PathVariable UUID orderId) {
        var order = service.get(currentCustomerId(), orderId);
        return respond(order, service.restaurantOf(order).orElse(null));
    }

    @PostMapping("/{orderId}/expedite")
    public OrderResponse expedite(@PathVariable UUID orderId) {
        return respond(service.requestExpedite(currentCustomerId(), orderId));
    }

    @PatchMapping("/{orderId}/delivery-details")
    public OrderResponse changeDeliveryDetails(
            @PathVariable UUID orderId, @Valid @RequestBody DeliveryDetailsRequest request) {
        return respond(service.changeDeliveryDetails(currentCustomerId(), orderId, request.toChange()));
    }

    @PostMapping("/{orderId}/cancel")
    public OrderResponse cancel(@PathVariable UUID orderId, @Valid @RequestBody ReasonRequest request) {
        return respond(service.cancel(currentCustomerId(), orderId, request.reason()));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
