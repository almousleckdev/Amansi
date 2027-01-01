package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.TableRange;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

public record AddTableRangeRequest(
    @NotNull Integer first, @NotNull Integer last, @NotNull Integer seats, @Nullable String area) {

    TableRange toRange() {
        return new TableRange(first, last, seats, area);
    }
}
