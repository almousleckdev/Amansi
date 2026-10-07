package com.amansi.deliverydispatch.interfaces;

import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record AssignDriverRequest(@NotNull UUID driverId) {
}
