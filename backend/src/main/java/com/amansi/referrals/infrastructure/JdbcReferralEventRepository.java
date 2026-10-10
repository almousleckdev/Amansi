package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.EventActor;
import com.amansi.referrals.domain.ReferralEvent;
import com.amansi.referrals.domain.ReferralEventRepository;
import com.amansi.referrals.domain.ReferralEventType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcReferralEventRepository implements ReferralEventRepository {

    private static final String COLUMNS = "id, invitation_id, referral_id, type, actor_type, actor_id, detail, created_at";
    private static final RowMapper<ReferralEvent> MAPPER = (rs, rowNum) -> new ReferralEvent(
        rs.getObject("id", UUID.class), rs.getObject("invitation_id", UUID.class), rs.getObject("referral_id", UUID.class),
        ReferralEventType.valueOf(rs.getString("type")), EventActor.valueOf(rs.getString("actor_type")),
        rs.getObject("actor_id", UUID.class), rs.getString("detail"), rs.getTimestamp("created_at").toInstant());

    private final JdbcTemplate jdbc;

    JdbcReferralEventRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void record(ReferralEvent event) {
        jdbc.update("""
            insert into referrals.event (id, invitation_id, referral_id, type, actor_type, actor_id, detail, created_at)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            event.id(), event.invitationId(), event.referralId(), event.type().name(), event.actorType().name(), event.actorId(),
            event.detail(), Timestamp.from(event.createdAt()));
    }

    @Override
    public List<ReferralEvent> ofReferral(UUID referralId) {
        return jdbc.query(
            "select " + COLUMNS + " from referrals.event where referral_id = ? order by created_at, id", MAPPER, referralId);
    }

    @Override
    public List<ReferralEvent> ofInvitation(UUID invitationId) {
        return jdbc.query(
            "select " + COLUMNS + " from referrals.event where invitation_id = ? order by created_at, id", MAPPER, invitationId);
    }
}
