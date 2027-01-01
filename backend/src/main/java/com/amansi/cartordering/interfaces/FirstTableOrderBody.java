package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.TableVisit;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record FirstTableOrderBody(
    @NotBlank @Size(max = 64) String tableCode, @NotNull @Min(1) @Max(TableVisit.LARGEST_PARTY) Integer partySize,
    @NotNull @Valid TableOrderBody order) {
}
