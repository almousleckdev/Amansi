package com.amansi.testsupport;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

public final class ReferralSeed {

    private final JdbcTemplate jdbc;

    public ReferralSeed(String jdbcUrl) {
        this.jdbc = new JdbcTemplate(new DriverManagerDataSource(jdbcUrl, "postgres", "postgres"));
    }

    public void markDelivered(UUID orderId, long foodSubtotalMinorUnits) {
        var now = Instant.now();
        jdbc.update("""
            update cartordering.orders
            set status = 'DELIVERED', paid_at = ?, delivered_at = ?, subtotal_minor_units = ?
            where id = ?
            """, Timestamp.from(now.minus(Duration.ofHours(1))), Timestamp.from(now), foodSubtotalMinorUnits, orderId);
    }

    public void markPaidInProgress(UUID orderId) {
        jdbc.update("update cartordering.orders set status = 'PREPARING', paid_at = now() where id = ?", orderId);
    }

    public void markCancelled(UUID orderId) {
        jdbc.update("update cartordering.orders set status = 'CANCELLED' where id = ?", orderId);
    }

    public void ageInvitation(UUID invitationId, int days) {
        jdbc.update("""
            update referrals.invitation
            set created_at = created_at - make_interval(days => ?), expires_at = expires_at - make_interval(days => ?)
            where id = ?
            """, days, days, invitationId);
    }

    public void ageReferral(UUID referralId, int days) {
        jdbc.update("update referrals.referral set attached_at = attached_at - make_interval(days => ?) where id = ?", days, referralId);
    }

    public void setInvitationStatus(UUID invitationId, String status) {
        jdbc.update("update referrals.invitation set status = ? where id = ?", status, invitationId);
    }

    public String invitationStatus(UUID invitationId) {
        return jdbc.queryForObject("select status from referrals.invitation where id = ?", String.class, invitationId);
    }

    public String referralStatus(UUID referralId) {
        return jdbc.queryForObject("select status from referrals.referral where id = ?", String.class, referralId);
    }

    public int rewardCount(UUID referralId) {
        return count("select count(*) from referrals.reward where referral_id = ?", referralId);
    }

    public int couponsHeldBy(UUID customerId) {
        return count("select count(*) from promotions.coupon where holder_customer_id = ?", customerId);
    }

    public int referralsOf(UUID invitationId) {
        return count("select count(*) from referrals.referral where invitation_id = ?", invitationId);
    }

    public int eventCount(UUID referralId, String type) {
        return count("select count(*) from referrals.event where referral_id = ? and type = ?", referralId, type);
    }

    public int unlocks(UUID customerId) {
        return count("select count(*) from referrals.unlock where customer_id = ?", customerId);
    }

    private int count(String sql, Object... arguments) {
        var total = jdbc.queryForObject(sql, Integer.class, arguments);
        return total == null ? 0 : total;
    }
}
