package com.amansi.booking.interfaces;

import com.fasterxml.jackson.annotation.JsonUnwrapped;
import org.jspecify.annotations.Nullable;

public record VendorPartyResponse(@JsonUnwrapped PartyResponse party, @Nullable BookingClientResponse customer) {
}
