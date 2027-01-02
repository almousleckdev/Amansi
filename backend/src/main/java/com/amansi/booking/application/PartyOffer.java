package com.amansi.booking.application;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.LocalTime;
import java.util.Set;
import java.util.UUID;

public record PartyOffer(
    LocalTime time, String included, @Nullable Money pricePerPerson, boolean wholeAddress, Set<UUID> tables) {
}
