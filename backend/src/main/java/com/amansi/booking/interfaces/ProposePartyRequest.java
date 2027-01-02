package com.amansi.booking.interfaces;

import com.amansi.booking.application.PartyOffer;
import com.amansi.booking.domain.PartyProposal;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.time.LocalTime;
import java.util.Set;
import java.util.UUID;

public record ProposePartyRequest(
    @NotNull LocalTime time,
    @NotBlank @Size(max = PartyProposal.MAX_INCLUDED_LENGTH) String included,
    @Nullable @Min(0) @Max(10_000_000) Long pricePerPersonMinorUnits,
    boolean wholeAddress,
    @Nullable @Size(max = 200) Set<@NotNull UUID> tableIds) {

    PartyOffer toOffer() {
        return new PartyOffer(
            time, included,
            pricePerPersonMinorUnits == null ? null : Money.of(pricePerPersonMinorUnits, CurrencyCode.XOF), wholeAddress,
            tableIds == null ? Set.of() : tableIds);
    }
}
