package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderRequest;
import com.amansi.cartordering.domain.PaymentMethod;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.List;
import java.util.UUID;

public record TableOrderBody(
    @NotNull PaymentMethod payment, @NotEmpty @Size(max = 50) List<@Valid @NotNull TableLineRequest> lines,
    @NotNull @Valid ExpectedTotal expectedTotal, @NotNull UUID requestId) {

    TableOrderRequest toRequest() {
        return new TableOrderRequest(
            payment, lines.stream().map(TableLineRequest::toLine).toList(), expectedTotal.toMoney(), requestId);
    }
}
