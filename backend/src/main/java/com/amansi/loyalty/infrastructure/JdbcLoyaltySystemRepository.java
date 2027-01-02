package com.amansi.loyalty.infrastructure;

import com.amansi.loyalty.domain.LoyaltyGift;
import com.amansi.loyalty.domain.LoyaltyRule;
import com.amansi.loyalty.domain.LoyaltySystemRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcLoyaltySystemRepository implements LoyaltySystemRepository {

    private static final int BATCH = 200;

    private final JdbcTemplate jdbc;

    JdbcLoyaltySystemRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<LoyaltyGift> firstReadyOf(UUID customerId, UUID businessId, Instant now) {
        return jdbc.query(
                """
                select * from loyalty.gift
                where customer_id = ? and business_id = ? and used_at is null and expires_at > ?
                order by expires_at, id limit 1
                """,
                LoyaltyRows::gift, customerId, businessId, Timestamp.from(now))
            .stream().findFirst();
    }

    @Override
    public void giveBack(UUID orderId) {
        jdbc.update("update loyalty.gift set used_at = null, order_id = null where order_id = ?", orderId);
    }

    @Override
    public List<LoyaltyGift> claimReminders(Instant now) {
        return jdbc.query(
            """
            update loyalty.gift set reminded_at = ?
            where id in (
                select id from loyalty.gift
                where used_at is null and reminded_at is null and expires_at > ? and expires_at <= ?
                order by expires_at
                limit ?
                for update skip locked)
            returning *
            """,
            LoyaltyRows::gift, Timestamp.from(now), Timestamp.from(now),
            Timestamp.from(now.plus(LoyaltyRule.REMINDED_BEFORE_THE_END)), BATCH);
    }

    @Override
    public int removeAbandonedCards(Instant now) {
        return jdbc.update(
            """
            delete from loyalty.card c using loyalty.programme p
            where p.business_id = c.business_id and c.completed_at is null and p.stopped_at <= ?
            """,
            Timestamp.from(now.minus(LoyaltyRule.CARDS_OUTLIVE_THE_PROGRAMME)));
    }

    @Override
    public void eraseCustomer(UUID customerId) {
        jdbc.update("delete from loyalty.card where customer_id = ?", customerId);
    }

    @Override
    public void eraseBusiness(UUID businessId) {
        jdbc.update("delete from loyalty.card where business_id = ?", businessId);
        jdbc.update("delete from loyalty.programme where business_id = ?", businessId);
    }
}
