package com.amansi.booking.interfaces;

public record BookingPriceResponse(long amountMinorUnits, String currency) {

    static BookingPriceResponse of(com.amansi.sharedkernel.Money money) {
        return new BookingPriceResponse(money.amountMinorUnits(), money.currency().name());
    }
}
