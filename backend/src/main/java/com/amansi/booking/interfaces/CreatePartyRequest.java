package com.amansi.booking.interfaces;

import com.amansi.booking.application.NewParty;
import com.amansi.booking.domain.ExtraOffer;
import com.amansi.booking.domain.Occasion;
import com.amansi.booking.domain.PartyWish;
import com.amansi.sharedkernel.PhoneNumber;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.UUID;

public record CreatePartyRequest(
    @NotNull UUID locationId,
    @NotNull LocalDate date,
    @NotNull LocalTime time,
    @Min(1) @Max(1000) int partySize,
    @NotNull Occasion occasion,
    @Nullable @Size(max = PartyWish.MAX_MESSAGE_LENGTH) String message,
    @NotBlank String contactPhone,
    @Nullable @Size(max = ExtraOffer.MOST) List<@NotNull UUID> extras) {

    NewParty toNewParty() {
        return new NewParty(
            locationId, date, time, partySize, occasion, message, PhoneNumber.of(contactPhone.trim()),
            extras == null ? List.of() : extras);
    }
}
