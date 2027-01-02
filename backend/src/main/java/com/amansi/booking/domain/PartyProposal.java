package com.amansi.booking.domain;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

public record PartyProposal(
    UUID id, Instant startsAt, String included, @Nullable Money pricePerPerson, boolean wholeAddress, Set<UUID> tables) {

    public static final int MAX_INCLUDED_LENGTH = 500;

    public PartyProposal {
        included = included.strip();
        if (included.isEmpty() || included.length() > MAX_INCLUDED_LENGTH) {
            throw new IllegalArgumentException("what is included is 1 to " + MAX_INCLUDED_LENGTH + " characters");
        }
        tables = Set.copyOf(tables);
    }
}
