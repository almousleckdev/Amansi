package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.InvitationStatus;
import com.amansi.referrals.domain.ReferralInvitation;
import com.amansi.referrals.domain.ReferralInvitationRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcReferralInvitationRepository implements ReferralInvitationRepository {

    private static final String COLUMNS = """
        id, inviter_customer_id, status, max_referrals, created_at, expires_at, revoked_at, revoked_by, revoked_reason
        """;
    private static final RowMapper<ReferralInvitation> MAPPER = (rs, rowNum) -> {
        var revokedAt = rs.getTimestamp("revoked_at");
        return ReferralInvitation.restore(
            rs.getObject("id", UUID.class), rs.getObject("inviter_customer_id", UUID.class), rs.getInt("max_referrals"),
            rs.getTimestamp("created_at").toInstant(), rs.getTimestamp("expires_at").toInstant(),
            InvitationStatus.valueOf(rs.getString("status")), revokedAt == null ? null : revokedAt.toInstant(),
            rs.getObject("revoked_by", UUID.class), rs.getString("revoked_reason"));
    };

    private final JdbcTemplate jdbc;

    JdbcReferralInvitationRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void lockInviter(UUID inviterCustomerId) {
        jdbc.queryForObject("select pg_advisory_xact_lock(hashtextextended(?, 0))", Object.class, "referral-inviter:" + inviterCustomerId);
    }

    @Override
    public void insert(ReferralInvitation invitation) {
        jdbc.update("""
            insert into referrals.invitation (id, inviter_customer_id, status, max_referrals, created_at, expires_at)
            values (?, ?, ?, ?, ?, ?)
            """,
            invitation.id(), invitation.inviterCustomerId(), invitation.status().name(), invitation.maxReferrals(),
            Timestamp.from(invitation.createdAt()), Timestamp.from(invitation.expiresAt()));
    }

    @Override
    public void update(ReferralInvitation invitation) {
        jdbc.update("""
            update referrals.invitation
            set status = ?, revoked_at = ?, revoked_by = ?, revoked_reason = ?
            where id = ?
            """,
            invitation.status().name(), invitation.revokedAt() == null ? null : Timestamp.from(invitation.revokedAt()),
            invitation.revokedBy(), invitation.revokedReason(), invitation.id());
    }

    @Override
    public Optional<ReferralInvitation> findById(UUID id) {
        return jdbc.query("select " + COLUMNS + " from referrals.invitation where id = ?", MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<ReferralInvitation> findByIdForUpdate(UUID id) {
        return jdbc.query("select " + COLUMNS + " from referrals.invitation where id = ? for update", MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<ReferralInvitation> findActiveOf(UUID inviterCustomerId) {
        return jdbc.query(
            "select " + COLUMNS + " from referrals.invitation where inviter_customer_id = ? and status = 'ACTIVE'",
            MAPPER, inviterCustomerId).stream().findFirst();
    }

    @Override
    public Optional<Instant> lastCreatedAt(UUID inviterCustomerId) {
        return jdbc.query(
            "select max(created_at) as latest from referrals.invitation where inviter_customer_id = ?",
            (rs, rowNum) -> rs.getTimestamp("latest"), inviterCustomerId).stream()
            .filter(java.util.Objects::nonNull).map(Timestamp::toInstant).findFirst();
    }

    @Override
    public List<UUID> activeExpiredAt(Instant moment, int limit) {
        return jdbc.query(
            "select id from referrals.invitation where status = 'ACTIVE' and expires_at <= ? order by expires_at limit ?",
            (rs, rowNum) -> rs.getObject("id", UUID.class), Timestamp.from(moment), limit);
    }
}
