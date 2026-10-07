package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.Order;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record AcceptOrderRequest(
    @NotNull @Min(Order.MIN_PREPARATION_MINUTES) @Max(Order.MAX_PREPARATION_MINUTES) Integer preparationMinutes) {
}
