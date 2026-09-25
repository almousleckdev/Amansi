package com.amansi.cartordering.interfaces;

import jakarta.validation.constraints.NotNull;

public record ChangeQuantityRequest(@NotNull Integer quantity) {
}
