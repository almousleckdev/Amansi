package com.amansi.cartordering.interfaces;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

public record PayTableBillRequest(@NotNull @Valid ExpectedTotal expectedTotal, @Nullable Boolean wholeTable) {

    boolean forTheWholeTable() {
        return wholeTable == null || wholeTable;
    }
}
