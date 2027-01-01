package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.RequestedTableLine;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.Set;
import java.util.UUID;

public record TableLineRequest(
    @NotNull UUID productId, @Nullable @Size(max = 50) Set<UUID> optionIds, @NotNull @Min(1) @Max(50) Integer quantity) {

    RequestedTableLine toLine() {
        return new RequestedTableLine(productId, optionIds == null ? Set.of() : optionIds, quantity);
    }
}
