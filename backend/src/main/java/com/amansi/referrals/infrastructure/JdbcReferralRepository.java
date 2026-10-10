package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.Referral;
import com.amansi.referrals.domain.ReferralRepository;
import com.amansi.referrals.domain.ReferralStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcReferralRepository implements ReferralRepository {

    private static final String COLUMNS = """
        id, invitation_id, inviter_customer_id, referred_customer_id, status, attached_at, registered_at, qualifying_order_id,
        qualified_at, rewarded_at, rejection_reason, updated_at
        """;
    private static final RowMapper<Referral> MAPPER = (rs, rowNum) -> Referral.restore(
        rs.getObject("id", UUID.class), rs.getObject("invitation_id", UUID.class),
        rs.getObject("inviter_customer_id", UUID.class), rs.getObject("referred_customer_id", UUID.class),
        rs.getTimestamp("attached_at").toInstant(), ReferralStatus.valueOf(rs.getString("status")),
        instantOf(rs.getTimestamp("registered_at")), rs.getObject("qualifying_order_id", UUID.class),
        instantOf(rs.getTimestamp("qualified_at")), instantOf(rs.getTimestamp("rewarded_at")), rs.getString("rejection_reason"),
        rs.getTimestamp("updated_at").toInstant());

    private final JdbcTemplate jdbc;

    JdbcReferralRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    private static @Nullable Instant instantOf(@Nullable Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toInstant();
    }

    private static @Nullable Timestamp timestampOf(@Nullable Instant instant) {
        return instant == null ? null : Timestamp.from(instant);
    }

    @Override
    public boolean insert(Referral referral) {
        try {
            jdbc.update("""
                insert into referrals.referral (
                    id, invitation_id, inviter_customer_id, referred_customer_id, status, attached_at, updated_at)
                values (?, ?, ?, ?, ?, ?, ?)
                """,
                referral.id(), referral.invitationId(), referral.inviterCustomerId(), referral.referredCustomerId(),
                referral.status().name(), Timestamp.from(referral.attachedAt()), Timestamp.from(referral.updatedAt()));
            return true;
        } catch (DuplicateKeyException duplicate) {
            return false;
        }
    }

    @Override
    public void update(Referral referral) {
        jdbc.update("""
            update referrals.referral
            set status = ?, registered_at = ?, qualifying_order_id = ?, qualified_at = ?, rewarded_at = ?,
                rejection_reason = ?, updated_at = ?
            where id = ?
            """,
            referral.status().name(), timestampOf(referral.registeredAt()), referral.qualifyingOrderId(),
            timestampOf(referral.qualifiedAt()), timestampOf(referral.rewardedAt()), referral.rejectionReason(),
            Timestamp.from(referral.updatedAt()), referral.id());
    }

    @Override
    public Optional<Referral> findById(UUID id) {
        return jdbc.query("select " + COLUMNS + " from referrals.referral where id = ?", MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<Referral> findByIdForUpdate(UUID id) {
        return jdbc.query("select " + COLUMNS + " from referrals.referral where id = ? for update", MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<Referral> findByReferredCustomerForUpdate(UUID referredCustomerId) {
        return jdbc.query(
            "select " + COLUMNS + " from referrals.referral where referred_customer_id = ? for update", MAPPER, referredCustomerId)
            .stream().findFirst();
    }

    @Override
    public Optional<Referral> findByReferredCustomer(UUID referredCustomerId) {
        return jdbc.query(
            "select " + COLUMNS + " from referrals.referral where referred_customer_id = ?", MAPPER, referredCustomerId)
            .stream().findFirst();
    }

    @Override
    public boolean existsForReferredCustomer(UUID referredCustomerId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from referrals.referral where referred_customer_id = ?)", Boolean.class, referredCustomerId));
    }

    @Override
    public long countTakingASlot(UUID invitationId) {
        var total = jdbc.queryForObject("""
            select count(*) from referrals.referral
            where invitation_id = ? and status in ('PENDING', 'REGISTERED', 'QUALIFIED', 'REWARDED')
            """, Long.class, invitationId);
        return total == null ? 0 : total;
    }

    @Override
    public Page<Referral> pageOfInviter(UUID inviterCustomerId, PageRequest pageRequest) {
        return search(null, inviterCustomerId, pageRequest);
    }

    @Override
    public Page<Referral> search(@Nullable ReferralStatus status, @Nullable UUID inviterCustomerId, PageRequest pageRequest) {
        var conditions = new StringBuilder(" where true");
        var arguments = new ArrayList<Object>();
        if (status != null) {
            conditions.append(" and status = ?");
            arguments.add(status.name());
        }
        if (inviterCustomerId != null) {
            conditions.append(" and inviter_customer_id = ?");
            arguments.add(inviterCustomerId);
        }
        var total = jdbc.queryForObject("select count(*) from referrals.referral" + conditions, Long.class, arguments.toArray());
        var pageArguments = new ArrayList<>(arguments);
        pageArguments.add(pageRequest.size());
        pageArguments.add(pageRequest.offset());
        var items = jdbc.query(
            "select " + COLUMNS + " from referrals.referral" + conditions + " order by attached_at desc, id limit ? offset ?",
            MAPPER, pageArguments.toArray());
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public List<Referral> openAfter(@Nullable UUID afterReferralId, int limit) {
        return afterReferralId == null
            ? jdbc.query("""
                select %s from referrals.referral where status in ('PENDING', 'REGISTERED', 'QUALIFIED') order by id limit ?
                """.formatted(COLUMNS), MAPPER, limit)
            : jdbc.query("""
                select %s from referrals.referral
                where status in ('PENDING', 'REGISTERED', 'QUALIFIED') and id > ? order by id limit ?
                """.formatted(COLUMNS), MAPPER, afterReferralId, limit);
    }
}
