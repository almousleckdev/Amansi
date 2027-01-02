package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingExtra;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

final class ChosenExtraRows {

    private final NamedParameterJdbcTemplate named;
    private final String table;
    private final String owner;

    private ChosenExtraRows(JdbcTemplate jdbc, String table, String owner) {
        this.named = new NamedParameterJdbcTemplate(jdbc);
        this.table = table;
        this.owner = owner;
    }

    static ChosenExtraRows ofBookings(JdbcTemplate jdbc) {
        return new ChosenExtraRows(jdbc, "booking.booking_extra", "booking_id");
    }

    static ChosenExtraRows ofParties(JdbcTemplate jdbc) {
        return new ChosenExtraRows(jdbc, "booking.party_extra", "party_id");
    }

    void replace(UUID ownerId, UUID businessId, List<BookingExtra> extras) {
        named.update("delete from " + table + " where " + owner + " = :owner", Map.of("owner", ownerId));
        var position = 0;
        for (var extra : extras) {
            named.update(
                "insert into " + table + " (" + owner + """
                    , extra_id, business_id, name, price_minor_units, currency, position)
                    values (:owner, :extra, :business, :name, :price, :currency, :position)
                    """,
                new MapSqlParameterSource("owner", ownerId).addValue("extra", extra.extraId())
                    .addValue("business", businessId).addValue("name", extra.name())
                    .addValue("price", extra.price().amountMinorUnits())
                    .addValue("currency", extra.price().currency().name()).addValue("position", position++));
        }
    }

    Map<UUID, List<BookingExtra>> of(Collection<UUID> ownerIds) {
        var extras = new HashMap<UUID, List<BookingExtra>>();
        if (ownerIds.isEmpty()) {
            return extras;
        }
        named.query(
            "select " + owner + ", extra_id, name, price_minor_units, currency from " + table
                + " where " + owner + " in (:ids) order by position",
            Map.of("ids", ownerIds),
            rs -> {
                extras.computeIfAbsent(rs.getObject(owner, UUID.class), id -> new ArrayList<>()).add(new BookingExtra(
                    rs.getObject("extra_id", UUID.class), rs.getString("name"),
                    Money.of(rs.getLong("price_minor_units"), CurrencyCode.valueOf(rs.getString("currency")))));
            });
        return extras;
    }
}
