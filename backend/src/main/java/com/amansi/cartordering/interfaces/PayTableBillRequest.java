package com.amansi.cartordering.interfaces;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;

public record PayTableBillRequest(@NotNull @Valid ExpectedTotal expectedTotal) {
}
