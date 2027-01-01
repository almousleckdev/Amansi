package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.BudgetMonth;
import com.amansi.promotions.domain.CouponGift;
import com.amansi.promotions.domain.CouponGiftRepository;
import com.amansi.promotions.domain.GiftOrigin;
import com.amansi.promotions.domain.GiftReason;
import com.amansi.promotions.domain.GiftUsage;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;

@Repository
class CouponGiftJdbcRepository implements CouponGiftRepository {

    private static final String REDEEMED = """
        exists (select 1 from promotions.coupon_redemption r where r.coupon_id = g.coupon_id and r.status <> 'RELEASED')
        """;

    private final JdbcTemplate jdbc;

    CouponGiftJdbcRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = adminJdbc;
    }

    @Override
    public void lockBudget() {
        jdbc.queryForObject("select pg_advisory_xact_lock(hashtextextended('promotions.coupon_gift', 0))::text", String.class);
    }

    @Override
    public boolean hasGiftOn(UUID customerId, LocalDate day) {
        return exists("customer_id = ? and given_on = ?", customerId, day);
    }

    @Override
    public boolean hasWelcome(UUID customerId) {
        return exists("customer_id = ? and reason = 'WELCOME'", customerId);
    }

    @Override
    public boolean hasReturnSince(UUID customerId, Instant moment) {
        return exists("customer_id = ? and reason = 'RETURN' and given_at >= ?", customerId, OfferColumns.timestamp(moment));
    }

    @Override
    public Set<UUID> campaignsGivenTo(UUID customerId) {
        return Set.copyOf(jdbc.queryForList(
            "select campaign_id from promotions.coupon_gift where customer_id = ? and campaign_id is not null", UUID.class, customerId));
    }

    @Override
    public GiftUsage usageIn(BudgetMonth month, Instant now) {
        return Objects.requireNonNull(jdbc.queryForObject(
            "select coalesce(sum(amount_minor_units) filter (where redeemed or valid_until > ?), 0) as committed, count(*) as given, "
                + "count(*) filter (where redeemed) as used, coalesce(sum(redeemed_amount), 0) as amount_used from ("
                + "select g.amount_minor_units, g.valid_until, " + REDEEMED + " as redeemed, "
                + "(select sum(r.amount_minor_units) from promotions.coupon_redemption r "
                + "where r.coupon_id = g.coupon_id and r.status <> 'RELEASED') as redeemed_amount "
                + "from promotions.coupon_gift g where g.given_at >= ? and g.given_at < ?) gifts",
            (rs, rowNum) -> new GiftUsage(rs.getLong("committed"), rs.getLong("given"), rs.getLong("used"), rs.getLong("amount_used")),
            OfferColumns.timestamp(now), OfferColumns.timestamp(month.from()), OfferColumns.timestamp(month.until())));
    }

    @Override
    public long committedToCampaign(UUID campaignId, Instant now) {
        return Objects.requireNonNull(jdbc.queryForObject("""
            select (select coalesce(sum(g.amount_minor_units), 0) from promotions.coupon_gift g
                     where g.campaign_id = ? and (g.valid_until > ? or
            """ + REDEEMED + """
                     ))
                 + (select coalesce(sum(a.amount_minor_units), 0) from promotions.promotion_application a
                      join promotions.promotion p on p.id = a.promotion_id
                     where p.campaign_id = ? and a.status <> 'RELEASED')
                 + (select coalesce(sum(r.amount_minor_units), 0) from promotions.coupon_redemption r
                      join promotions.coupon c on c.id = r.coupon_id
                     where c.campaign_id = ? and c.source <> 'GIFT' and r.status <> 'RELEASED')
            """, Long.class, campaignId, OfferColumns.timestamp(now), campaignId, campaignId));
    }

    @Override
    public void insert(CouponGift gift) {
        jdbc.update("""
            insert into promotions.coupon_gift
                (coupon_id, customer_id, reason, campaign_id, amount_minor_units, valid_until, given_at, given_on)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """, gift.couponId(), gift.customerId(), gift.reason().name(), gift.campaignId(), gift.amount(),
            OfferColumns.timestamp(gift.validUntil()), OfferColumns.timestamp(gift.givenAt()), gift.givenOn());
    }

    @Override
    public Map<UUID, GiftOrigin> originsOfGiftsTo(UUID customerId) {
        var origins = new HashMap<UUID, GiftOrigin>();
        jdbc.query("""
            select g.coupon_id, g.reason, c.headline from promotions.coupon_gift g
            left join promotions.campaign c on c.id = g.campaign_id
            where g.customer_id = ?
            """, rs -> {
                origins.put(
                    rs.getObject("coupon_id", UUID.class), new GiftOrigin(GiftReason.valueOf(rs.getString("reason")), rs.getString("headline")));
            }, customerId);
        return origins;
    }

    private boolean exists(String condition, Object... arguments) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from promotions.coupon_gift where " + condition + ")", Boolean.class, arguments));
    }
}
