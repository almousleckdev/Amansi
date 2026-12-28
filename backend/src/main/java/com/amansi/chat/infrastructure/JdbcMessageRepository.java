package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.CallNote;
import com.amansi.chat.domain.CallOutcome;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.MessageKind;
import com.amansi.chat.domain.MessageRepository;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyRole;
import com.amansi.chat.domain.VoiceNote;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Duration;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcMessageRepository implements MessageRepository {

    private static final String COLUMNS = """
        id, conversation_id, sequence, sender_role, sender_id, sender_account_id, client_message_id, kind, body, image_url,
        voice_url, voice_duration_ms, call_outcome, call_duration_ms, created_at, order_id, order_reference
        """;
    private static final RowMapper<Message> MAPPER = (rs, rowNum) -> new Message(
        rs.getObject("id", UUID.class), rs.getObject("conversation_id", UUID.class), rs.getLong("sequence"),
        new Party(PartyRole.valueOf(rs.getString("sender_role")), rs.getObject("sender_id", UUID.class)),
        rs.getObject("sender_account_id", UUID.class), rs.getObject("client_message_id", UUID.class),
        MessageKind.valueOf(rs.getString("kind")), rs.getString("body"), rs.getString("image_url"),
        voiceOf(rs), callOf(rs),
        rs.getTimestamp("created_at").toInstant(), rs.getObject("order_id", UUID.class), rs.getString("order_reference"));

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcMessageRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public void insert(Message message) {
        var voice = message.voice();
        var call = message.call();
        jdbc.update("""
            insert into chat.message (
                id, conversation_id, sequence, sender_role, sender_id, sender_account_id, client_message_id, kind, body,
                image_url, voice_url, voice_duration_ms, call_outcome, call_duration_ms, created_at, order_id, order_reference)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            message.id(), message.conversationId(), message.sequence(), message.sender().role().name(),
            message.sender().id(), message.senderAccountId(), message.clientMessageId(), message.kind().name(),
            message.body(), message.imageUrl(), voice == null ? null : voice.url(),
            voice == null ? null : voice.duration().toMillis(), call == null ? null : call.outcome().name(),
            call == null || call.duration() == null ? null : call.duration().toMillis(), Timestamp.from(message.createdAt()), message.orderId(),
            message.orderReference());
    }

    @Override
    public Optional<Message> findByClientMessageId(UUID conversationId, Party sender, UUID clientMessageId) {
        return jdbc.query("""
            select %s from chat.message
            where conversation_id = ? and sender_role = ? and sender_id = ? and client_message_id = ?
            """.formatted(COLUMNS), MAPPER, conversationId, sender.role().name(), sender.id(), clientMessageId)
            .stream().findFirst();
    }

    @Override
    public List<Message> before(UUID conversationId, long beforeSequence, long visibleAfterSequence, int limit) {
        return jdbc.query(
            "select " + COLUMNS + " from chat.message where conversation_id = ? and sequence < ? and sequence > ?"
                + " order by sequence desc limit ?",
            MAPPER, conversationId, beforeSequence, visibleAfterSequence, limit);
    }

    @Override
    public List<Message> after(UUID conversationId, long afterSequence, int limit) {
        return jdbc.query(
            "select " + COLUMNS + " from chat.message where conversation_id = ? and sequence > ? order by sequence limit ?",
            MAPPER, conversationId, afterSequence, limit);
    }

    @Override
    public Map<UUID, Message> lastOf(Collection<UUID> conversationIds) {
        var latest = new HashMap<UUID, Message>();
        if (conversationIds.isEmpty()) {
            return latest;
        }
        named.query(
            "select distinct on (conversation_id) " + COLUMNS
                + " from chat.message where conversation_id in (:ids) order by conversation_id, sequence desc",
            new MapSqlParameterSource("ids", conversationIds), MAPPER)
            .forEach(message -> latest.put(message.conversationId(), message));
        return latest;
    }

    private static @Nullable CallNote callOf(ResultSet rs) throws SQLException {
        var outcome = rs.getString("call_outcome");
        if (outcome == null) {
            return null;
        }
        var durationMs = rs.getObject("call_duration_ms", Integer.class);
        return new CallNote(CallOutcome.valueOf(outcome), durationMs == null ? null : Duration.ofMillis(durationMs));
    }

    private static @Nullable VoiceNote voiceOf(ResultSet rs) throws SQLException {
        var url = rs.getString("voice_url");
        return url == null ? null : new VoiceNote(url, Duration.ofMillis(rs.getLong("voice_duration_ms")));
    }
}
