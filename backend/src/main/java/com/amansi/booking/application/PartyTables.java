package com.amansi.booking.application;

import com.amansi.booking.domain.PartyRequest;
import com.amansi.vendormanagement.application.BookableTable;

import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;

final class PartyTables {

    private PartyTables() {
    }

    static Map<UUID, List<BookableTable>> of(
            List<PartyRequest> parties, Function<Collection<UUID>, Map<UUID, BookableTable>> read) {
        var kept = new HashMap<UUID, List<UUID>>();
        for (var party : parties) {
            var proposal = party.proposal();
            if (proposal != null && !proposal.tables().isEmpty()) {
                kept.put(party.id(), List.copyOf(proposal.tables()));
            }
        }
        return TablesByBooking.of(kept, read);
    }
}
