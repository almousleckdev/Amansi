package com.amansi.loyalty.infrastructure;

import com.amansi.loyalty.domain.CardOfCustomer;
import com.amansi.loyalty.domain.LoyaltyGift;
import com.amansi.loyalty.domain.LoyaltyGiftRepository;
import com.amansi.loyalty.domain.LoyaltyRule;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcLoyaltyGiftRepository implements LoyaltyGiftRepository {

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcLoyaltyGiftRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public List<CardOfCustomer> cardsOf(Collection<UUID> customerIds, Instant now) {
        if (customerIds.isEmpty()) {
            return List.of();
        }
        return named.query(
            "select " + LoyaltyRows.CARD_COLUMNS
                + """
                , p.minimum_minor_units, p.currency
                from loyalty.card c join loyalty.programme p on p.business_id = c.business_id
                where c.customer_id in (:customers) and c.completed_at is null and (p.active or p.stopped_at > :stopped)
                order by c.started_at desc
                """,
            new MapSqlParameterSource().addValue("customers", customerIds)
                .addValue("stopped", Timestamp.from(now.minus(LoyaltyRule.CARDS_OUTLIVE_THE_PROGRAMME))),
            (rs, row) -> new CardOfCustomer(LoyaltyRows.card(rs, row), LoyaltyRows.minimum(rs)));
    }

    @Override
    public List<LoyaltyGift> readyOf(Collection<UUID> customerIds, Instant now) {
        if (customerIds.isEmpty()) {
            return List.of();
        }
        return named.query(
            """
            select * from loyalty.gift
            where customer_id in (:customers) and used_at is null and expires_at > :now
            order by expires_at
            """,
            new MapSqlParameterSource().addValue("customers", customerIds).addValue("now", Timestamp.from(now)),
            LoyaltyRows::gift);
    }

    @Override
    public boolean useInOrder(UUID giftId, UUID orderId, Instant now) {
        return jdbc.update(
            "update loyalty.gift set used_at = ?, order_id = ? where id = ? and used_at is null and expires_at > ?",
            Timestamp.from(now), orderId, giftId, Timestamp.from(now)) > 0;
    }

    @Override
    public boolean giveAtTable(UUID giftId, UUID customerId, UUID visitId, UUID staffAccountId, Instant now) {
        return jdbc.update(
            """
            update loyalty.gift set used_at = ?, visit_id = ?, given_by = ?
            where id = ? and customer_id = ? and used_at is null and expires_at > ?
            """,
            Timestamp.from(now), visitId, staffAccountId, giftId, customerId, Timestamp.from(now)) > 0;
    }
}
