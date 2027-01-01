package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.FinishedOfferRepository;
import com.amansi.promotions.domain.OfferKind;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.UUID;

@Repository
class JdbcFinishedOfferRepository implements FinishedOfferRepository {

    private final JdbcTemplate jdbc;

    JdbcFinishedOfferRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean exists(OfferKind kind, UUID id) {
        return !jdbc.queryForList("select id from " + tableOf(kind) + " where id = ?", UUID.class, id).isEmpty();
    }

    @Override
    public boolean removeFromList(OfferKind kind, UUID id, Instant now) {
        var moment = OfferColumns.timestamp(now);
        return jdbc.update(
            "update " + tableOf(kind) + """
                 set removed_at = coalesce(removed_at, ?), status = 'ENDED', updated_at = ?
                where id = ? and (status = 'ENDED' or valid_until <= ?)
                """,
            moment, moment, id, moment) == 1;
    }

    private static String tableOf(OfferKind kind) {
        return switch (kind) {
            case PROMOTION -> "promotions.promotion";
            case COUPON -> "promotions.coupon";
            case CAMPAIGN -> "promotions.campaign";
        };
    }
}
