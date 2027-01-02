package com.amansi.booking.interfaces;

import com.amansi.booking.application.NewBooking;
import com.amansi.booking.application.RequestedItem;
import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.ExtraOffer;
import com.amansi.booking.domain.Occasion;
import com.amansi.sharedkernel.PhoneNumber;
import jakarta.validation.Valid;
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

public record CreateBookingRequest(
    @NotNull UUID locationId,
    @NotNull LocalDate date,
    @NotNull LocalTime time,
    @Min(1) @Max(1000) int partySize,
    @NotNull Occasion occasion,
    @Nullable @Size(max = Booking.MAX_NOTE_LENGTH) String note,
    @NotBlank String contactPhone,
    @Nullable @Size(max = Booking.MAX_ITEMS) List<@Valid CreateBookingItemRequest> items,
    @Nullable @Size(max = ExtraOffer.MOST) List<@NotNull UUID> extras) {

    static List<RequestedItem> requestedItems(@Nullable List<CreateBookingItemRequest> items) {
        return items == null
            ? List.of()
            : items.stream()
                .map(item -> new RequestedItem(
                    item.productId(), item.optionIds() == null ? List.of() : item.optionIds(), item.quantity()))
                .toList();
    }

    NewBooking toNewBooking() {
        return new NewBooking(
            locationId, date, time, partySize, occasion, note, PhoneNumber.of(contactPhone.trim()),
            requestedItems(items), extras == null ? List.of() : extras);
    }
}
