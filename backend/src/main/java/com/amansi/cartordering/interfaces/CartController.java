package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.CartService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/cart")
public class CartController {

    private final CartService service;

    public CartController(CartService service) {
        this.service = service;
    }

    @GetMapping
    public CartResponse get() {
        return CartResponse.from(service.view(currentCustomerId()));
    }

    @PostMapping("/items")
    @ResponseStatus(HttpStatus.CREATED)
    public CartResponse addItem(@Valid @RequestBody AddCartItemRequest request) {
        var optionIds = request.optionIds() == null ? List.<UUID>of() : request.optionIds();
        return CartResponse.from(service.addItem(
            currentCustomerId(), request.locationId(), request.productId(), optionIds, request.quantity()));
    }

    @PutMapping("/items/{lineId}")
    public CartResponse changeQuantity(@PathVariable UUID lineId, @Valid @RequestBody ChangeQuantityRequest request) {
        return CartResponse.from(service.changeQuantity(currentCustomerId(), lineId, request.quantity()));
    }

    @DeleteMapping("/items/{lineId}")
    public CartResponse removeLine(@PathVariable UUID lineId) {
        return CartResponse.from(service.removeLine(currentCustomerId(), lineId));
    }

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void clear() {
        service.clear(currentCustomerId());
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
