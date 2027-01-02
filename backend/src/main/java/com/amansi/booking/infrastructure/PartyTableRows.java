package com.amansi.booking.infrastructure;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.util.Collection;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

final class PartyTableRows {

    private final NamedParameterJdbcTemplate named;

    PartyTableRows(JdbcTemplate jdbc) {
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    void replace(UUID partyId, UUID businessId, Set<UUID> tableIds) {
        named.update("delete from booking.party_table where party_id = :party", Map.of("party", partyId));
        for (var tableId : tableIds) {
            named.update(
                "insert into booking.party_table (party_id, table_id, business_id) values (:party, :table, :business)",
                Map.of("party", partyId, "table", tableId, "business", businessId));
        }
    }

    Map<UUID, Set<UUID>> of(Collection<UUID> partyIds) {
        var tables = new HashMap<UUID, Set<UUID>>();
        if (!partyIds.isEmpty()) {
            named.query(
                "select party_id, table_id from booking.party_table where party_id in (:ids)", Map.of("ids", partyIds),
                rs -> {
                    tables.computeIfAbsent(rs.getObject("party_id", UUID.class), id -> new HashSet<>())
                        .add(rs.getObject("table_id", UUID.class));
                });
        }
        return tables;
    }
}
