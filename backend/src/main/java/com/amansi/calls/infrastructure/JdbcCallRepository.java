package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallEndReason;
import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.CallRole;
import com.amansi.calls.domain.CallStatus;
import com.amansi.calls.domain.RoomToClose;
import com.amansi.calls.domain.VoiceCall;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Stream;

@Repository
class JdbcCallRepository implements CallRepository {

    private static final String SELECT = """
        select id, conversation_id, order_reference, caller_role, caller_id, callee_role, callee_id, client_call_id, status,
            end_reason, created_at, answered_at, connected_at, ended_at, deadline_at, absent_since
        from calls.voice_call
        """;

    private static final RowMapper<VoiceCall> MAPPER = (rs, rowNum) -> new VoiceCall(
        rs.getObject("id", UUID.class), rs.getObject("conversation_id", UUID.class), rs.getString("order_reference"),
        partyOf(rs, "caller"), partyOf(rs, "callee"), rs.getObject("client_call_id", UUID.class),
        CallStatus.valueOf(rs.getString("status")), endReasonOf(rs), rs.getTimestamp("created_at").toInstant(),
        instantOf(rs, "answered_at"), instantOf(rs, "connected_at"), instantOf(rs, "ended_at"),
        instantOf(rs, "deadline_at"), instantOf(rs, "absent_since"));

    private final JdbcTemplate jdbc;

    JdbcCallRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean insertIfAbsent(VoiceCall call) {
        return jdbc.update("""
            insert into calls.voice_call (
                id, conversation_id, order_reference, caller_role, caller_id, callee_role, callee_id, client_call_id, status,
                end_reason, created_at, answered_at, connected_at, ended_at, deadline_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (caller_role, caller_id, client_call_id) do nothing
            """,
            call.id(), call.conversationId(), call.orderReference(), call.caller().role().name(), call.caller().id(),
            call.callee().role().name(), call.callee().id(), call.clientCallId(), call.status().name(),
            nameOf(call.endReason()), timestampOf(call.createdAt()), timestampOf(call.answeredAt()),
            timestampOf(call.connectedAt()), timestampOf(call.endedAt()), timestampOf(call.deadlineAt())) == 1;
    }

    @Override
    public boolean occupy(VoiceCall call) {
        return partiesInLockOrder(call).allMatch(party -> jdbc.update("""
            insert into calls.active_party (party_role, party_id, call_id) values (?, ?, ?)
            on conflict (party_role, party_id) do nothing
            """,
            party.role().name(), party.id(), call.id()) == 1);
    }

    @Override
    public void update(VoiceCall call) {
        jdbc.update("""
            update calls.voice_call
            set status = ?, end_reason = ?, answered_at = ?, connected_at = ?, ended_at = ?, deadline_at = ?,
                absent_since = ?
            where id = ?
            """,
            call.status().name(), nameOf(call.endReason()), timestampOf(call.answeredAt()),
            timestampOf(call.connectedAt()), timestampOf(call.endedAt()), timestampOf(call.deadlineAt()),
            timestampOf(call.absentSince()), call.id());
        if (!call.isLive()) {
            jdbc.update("delete from calls.active_party where call_id = ?", call.id());
        }
    }

    @Override
    public Optional<VoiceCall> findById(UUID id) {
        return one("where id = ?", id);
    }

    @Override
    public Optional<VoiceCall> findByIdForUpdate(UUID id) {
        return one("where id = ? for update", id);
    }

    @Override
    public Optional<VoiceCall> findDueForUpdate(UUID id, Instant now) {
        return one("where id = ? and deadline_at <= ? for update skip locked", id, Timestamp.from(now));
    }

    @Override
    public Optional<VoiceCall> findByClientCallId(CallParty caller, UUID clientCallId) {
        return one("where caller_role = ? and caller_id = ? and client_call_id = ?",
            caller.role().name(), caller.id(), clientCallId);
    }

    @Override
    public Optional<VoiceCall> findLiveOf(CallParty party) {
        return one("where id = (select call_id from calls.active_party where party_role = ? and party_id = ?)",
            party.role().name(), party.id());
    }

    @Override
    public List<UUID> dueIds(Instant now, int limit) {
        return jdbc.queryForList(
            "select id from calls.voice_call where deadline_at <= ? and status <> 'CONNECTING' order by deadline_at limit ?",
            UUID.class, Timestamp.from(now), limit);
    }

    @Override
    public List<UUID> idsToCheck(Instant now, Instant absentBefore, int limit) {
        return jdbc.queryForList("""
            select id from calls.voice_call
            where (status = 'CONNECTING' and deadline_at <= ?) or absent_since <= ?
            order by deadline_at limit ?
            """, UUID.class, Timestamp.from(now), Timestamp.from(absentBefore), limit);
    }

    @Override
    public void scheduleRoomClose(UUID callId, Instant dueAt) {
        jdbc.update("update calls.voice_call set room_close_due_at = ? where id = ?", Timestamp.from(dueAt), callId);
    }

    @Override
    public List<RoomToClose> roomsToClose(Instant now, int limit) {
        return jdbc.query("""
            select id, room_close_due_at from calls.voice_call where room_close_due_at <= ? order by room_close_due_at limit ?
            """,
            (rs, rowNum) -> new RoomToClose(rs.getObject("id", UUID.class), rs.getTimestamp("room_close_due_at").toInstant()),
            Timestamp.from(now), limit);
    }

    @Override
    public void roomClosed(RoomToClose room) {
        jdbc.update("update calls.voice_call set room_close_due_at = null where id = ? and room_close_due_at = ?",
            room.callId(), Timestamp.from(room.dueAt()));
    }

    @Override
    public List<UUID> liveIdsOfOrder(String orderReference) {
        return jdbc.queryForList(
            "select id from calls.voice_call where order_reference = ? and status <> 'ENDED'", UUID.class, orderReference);
    }

    private Optional<VoiceCall> one(String condition, Object... arguments) {
        return jdbc.query(SELECT + condition, MAPPER, arguments).stream().findFirst();
    }

    private static Stream<CallParty> partiesInLockOrder(VoiceCall call) {
        return call.caller().role() == CallRole.CUSTOMER
            ? Stream.of(call.caller(), call.callee())
            : Stream.of(call.callee(), call.caller());
    }

    private static CallParty partyOf(ResultSet rs, String side) throws SQLException {
        return new CallParty(CallRole.valueOf(rs.getString(side + "_role")), rs.getObject(side + "_id", UUID.class));
    }

    private static @Nullable CallEndReason endReasonOf(ResultSet rs) throws SQLException {
        var name = rs.getString("end_reason");
        return name == null ? null : CallEndReason.valueOf(name);
    }

    private static @Nullable Instant instantOf(ResultSet rs, String column) throws SQLException {
        var timestamp = rs.getTimestamp(column);
        return timestamp == null ? null : timestamp.toInstant();
    }

    private static @Nullable Timestamp timestampOf(@Nullable Instant instant) {
        return instant == null ? null : Timestamp.from(instant);
    }

    private static @Nullable String nameOf(@Nullable CallEndReason reason) {
        return reason == null ? null : reason.name();
    }
}
