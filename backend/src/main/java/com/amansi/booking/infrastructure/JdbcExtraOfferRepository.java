package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.ExtraOffer;
import com.amansi.booking.domain.ExtraOfferRepository;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
class JdbcExtraOfferRepository implements ExtraOfferRepository {

    private final JdbcTemplate jdbc;

    JdbcExtraOfferRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public List<ExtraOffer> of(UUID locationId) {
        return jdbc.query(
            "select id, name, price_minor_units, currency, days_ahead from booking.extra_offer where location_id = ? order by position",
            (rs, row) -> new ExtraOffer(
                rs.getObject("id", UUID.class), rs.getString("name"),
                Money.of(rs.getLong("price_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
                rs.getInt("days_ahead")),
            locationId);
    }

    @Override
    public void replace(UUID businessId, UUID locationId, List<ExtraOffer> offers) {
        jdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))::text", String.class, "booking-extras:" + locationId);
        jdbc.update("delete from booking.extra_offer where location_id = ?", locationId);
        var position = 0;
        for (var offer : offers) {
            jdbc.update(
                """
                insert into booking.extra_offer
                    (id, business_id, location_id, name, price_minor_units, currency, days_ahead, position)
                values (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                offer.id(), businessId, locationId, offer.name(), offer.price().amountMinorUnits(),
                offer.price().currency().name(), offer.daysAhead(), position++);
        }
    }
}
