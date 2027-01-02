package com.amansi.booking.interfaces;

import com.amansi.booking.domain.ExtraOffer;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record ExtraOfferRequest(
    @Nullable UUID id,
    @NotBlank @Size(max = ExtraOffer.MAX_NAME_LENGTH) String name,
    @Min(0) @Max(10_000_000) long priceMinorUnits,
    @Min(0) @Max(ExtraOffer.MOST_DAYS_AHEAD) int daysAhead) {

    ExtraOffer toOffer() {
        return new ExtraOffer(
            id == null ? UUID.randomUUID() : id, name, Money.of(priceMinorUnits, CurrencyCode.XOF), daysAhead);
    }
}
