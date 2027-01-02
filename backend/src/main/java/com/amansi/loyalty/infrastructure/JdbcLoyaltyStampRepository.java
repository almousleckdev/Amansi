package com.amansi.loyalty.infrastructure;

import com.amansi.loyalty.domain.CountedVisit;
import com.amansi.loyalty.domain.LoyaltyCard;
import com.amansi.loyalty.domain.LoyaltyGift;
import com.amansi.loyalty.domain.LoyaltyProgramme;
import com.amansi.loyalty.domain.LoyaltyStampRepository;
import com.amansi.loyalty.domain.StampedCard;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcLoyaltyStampRepository implements LoyaltyStampRepository {

    private final JdbcTemplate jdbc;

    JdbcLoyaltyStampRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void lock(UUID customerId, UUID businessId) {
        jdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))::text", String.class,
            "loyalty:" + customerId + ":" + businessId);
    }

    @Override
    public Optional<LoyaltyProgramme> programmeOf(UUID businessId) {
        return jdbc.query("select * from loyalty.programme where business_id = ?", LoyaltyRows::programme, businessId)
            .stream().findFirst();
    }

    @Override
    public boolean isStamped(CountedVisit visit, LocalDate day) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            """
            select exists (
                select 1 from loyalty.stamp
                where customer_id = ? and business_id = ?
                    and (source_id = ? or (visit_day = ? and taken_back_at is null)))
            """,
            Boolean.class, visit.customerId(), visit.businessId(), visit.sourceId(), day));
    }

    @Override
    public Optional<LoyaltyCard> openCardOf(UUID customerId, UUID businessId) {
        return jdbc.query(
                "select " + LoyaltyRows.CARD_COLUMNS
                    + " from loyalty.card c where c.customer_id = ? and c.business_id = ? and c.completed_at is null",
                LoyaltyRows::card, customerId, businessId)
            .stream().findFirst();
    }

    @Override
    public void start(LoyaltyCard card, Instant now) {
        jdbc.update(
            """
            insert into loyalty.card
                (id, business_id, customer_id, location_id, business_display_name, visits_needed, product_id,
                 product_name, started_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            card.id(), card.businessId(), card.customerId(), card.locationId(), card.businessName(), card.visitsNeeded(),
            card.dish().productId(), card.dish().name(), Timestamp.from(now));
    }

    @Override
    public void stamp(LoyaltyCard card, CountedVisit visit, LocalDate day) {
        jdbc.update(
            """
            insert into loyalty.stamp
                (id, card_id, business_id, customer_id, source_kind, source_id, visit_day, paid_minor_units, stamped_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            UUID.randomUUID(), card.id(), card.businessId(), card.customerId(), visit.kind().name(), visit.sourceId(),
            day, visit.paidMinorUnits(), Timestamp.from(visit.finishedAt()));
        jdbc.update(
            "update loyalty.card set location_id = ?, business_display_name = ? where id = ?",
            visit.locationId(), visit.businessName(), card.id());
    }

    @Override
    public void complete(LoyaltyCard card, LoyaltyGift gift, Instant now) {
        jdbc.update("update loyalty.card set completed_at = ? where id = ?", Timestamp.from(now), card.id());
        jdbc.update(
            """
            insert into loyalty.gift
                (id, card_id, business_id, customer_id, location_id, business_display_name, product_id, product_name,
                 won_at, expires_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            gift.id(), gift.cardId(), gift.businessId(), gift.customerId(), gift.locationId(), gift.businessName(),
            gift.dish().productId(), gift.dish().name(), Timestamp.from(now), Timestamp.from(gift.expiresAt()));
    }

    @Override
    public Optional<StampedCard> stampedBy(UUID sourceId) {
        return jdbc.query(
                "select " + LoyaltyRows.CARD_COLUMNS
                    + """
                    , t.id as stamp_id from loyalty.stamp t join loyalty.card c on c.id = t.card_id
                    where t.source_id = ? and t.taken_back_at is null
                    """,
                (rs, row) -> new StampedCard(
                    rs.getObject("stamp_id", UUID.class), LoyaltyRows.card(rs, row), rs.getTimestamp("completed_at") != null),
                sourceId)
            .stream().findFirst();
    }

    @Override
    public void takeBack(UUID stampId, Instant now) {
        jdbc.update("update loyalty.stamp set taken_back_at = ? where id = ?", Timestamp.from(now), stampId);
    }

    @Override
    public void moveLatestStamp(UUID fromCardId, UUID toCardId) {
        jdbc.update(
            """
            update loyalty.stamp set card_id = ?
            where id = (
                select id from loyalty.stamp where card_id = ? and taken_back_at is null
                order by stamped_at desc limit 1)
            """,
            toCardId, fromCardId);
    }

    @Override
    public boolean removeUnusedGift(UUID cardId) {
        return jdbc.update("delete from loyalty.gift where card_id = ? and used_at is null", cardId) > 0;
    }

    @Override
    public void reopen(UUID cardId) {
        jdbc.update("update loyalty.card set completed_at = null where id = ?", cardId);
    }

    @Override
    public void remove(UUID cardId) {
        jdbc.update("delete from loyalty.card where id = ?", cardId);
    }
}
