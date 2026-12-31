package com.amansi.booking.interfaces;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.Set;
import java.util.UUID;

public record ChosenTablesRequest(@NotEmpty @Size(max = 20) Set<@NotNull UUID> tableIds) {
}
