package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.ParticipantState;
import com.amansi.chat.domain.ParticipantStateRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Repository
class JdbcParticipantStateRepository implements ParticipantStateRepository {

    private static final String UNREAD_JOIN = """
        from chat.conversation c
        left join chat.participant_state s
            on s.conversation_id = c.id and s.party_role = :role and s.party_id = :party
        left join chat.message m
            on m.conversation_id = c.id
            and m.sequence > greatest(coalesce(s.last_read_sequence, 0), coalesce(s.cleared_through_sequence, 0))
            and not (m.sender_role = :role and m.sender_id = :party)
            and (m.kind <> 'CALL' or m.call_outcome = 'MISSED')
        """;

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcParticipantStateRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public ParticipantState stateOf(UUID conversationId, Party party) {
        return jdbc.query("""
            select last_read_sequence, last_delivered_sequence, cleared_through_sequence from chat.participant_state
            where conversation_id = ? and party_role = ? and party_id = ?
            """,
            (rs, rowNum) -> new ParticipantState(
                conversationId, party, rs.getLong("last_read_sequence"), rs.getLong("last_delivered_sequence"),
                rs.getLong("cleared_through_sequence")),
            conversationId, party.role().name(), party.id()).stream().findFirst()
            .orElseGet(() -> ParticipantState.untouched(conversationId, party));
    }

    @Override
    public boolean advanceRead(UUID conversationId, Party party, long sequence) {
        return jdbc.update("""
            insert into chat.participant_state (
                conversation_id, party_role, party_id, last_read_sequence, last_delivered_sequence, updated_at)
            values (?, ?, ?, ?, ?, ?)
            on conflict (conversation_id, party_role, party_id) do update
            set last_read_sequence = excluded.last_read_sequence,
                last_delivered_sequence = greatest(chat.participant_state.last_delivered_sequence, excluded.last_read_sequence),
                updated_at = excluded.updated_at
            where chat.participant_state.last_read_sequence < excluded.last_read_sequence
            """,
            conversationId, party.role().name(), party.id(), sequence, sequence, Timestamp.from(Instant.now())) > 0;
    }

    @Override
    public boolean advanceDelivered(UUID conversationId, Party party, long sequence) {
        return jdbc.update("""
            insert into chat.participant_state (
                conversation_id, party_role, party_id, last_read_sequence, last_delivered_sequence, updated_at)
            values (?, ?, ?, 0, ?, ?)
            on conflict (conversation_id, party_role, party_id) do update
            set last_delivered_sequence = excluded.last_delivered_sequence, updated_at = excluded.updated_at
            where chat.participant_state.last_delivered_sequence < excluded.last_delivered_sequence
            """,
            conversationId, party.role().name(), party.id(), sequence, Timestamp.from(Instant.now())) > 0;
    }

    @Override
    public void clear(UUID conversationId, Party party, long throughSequence, Instant now) {
        jdbc.update("""
            insert into chat.participant_state (
                conversation_id, party_role, party_id, last_read_sequence, last_delivered_sequence, updated_at, hidden_at,
                cleared_through_sequence)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (conversation_id, party_role, party_id) do update
            set hidden_at = excluded.hidden_at,
                cleared_through_sequence = greatest(chat.participant_state.cleared_through_sequence, excluded.cleared_through_sequence),
                last_read_sequence = greatest(chat.participant_state.last_read_sequence, excluded.cleared_through_sequence),
                updated_at = excluded.updated_at
            """,
            conversationId, party.role().name(), party.id(), throughSequence, throughSequence, Timestamp.from(now),
            Timestamp.from(now), throughSequence);
    }

    @Override
    public Map<UUID, Long> unreadCounts(Party party, Collection<UUID> conversationIds) {
        var counts = new HashMap<UUID, Long>();
        if (conversationIds.isEmpty()) {
            return counts;
        }
        var parameters = new MapSqlParameterSource("role", party.role().name())
            .addValue("party", party.id()).addValue("ids", conversationIds);
        named.query("select c.id, count(m.id) as unread " + UNREAD_JOIN + " where c.id in (:ids) group by c.id",
            parameters, rs -> {
                counts.put(rs.getObject("id", UUID.class), rs.getLong("unread"));
            });
        return counts;
    }

    @Override
    public long totalUnread(Party party) {
        var parameters = new MapSqlParameterSource("role", party.role().name()).addValue("party", party.id());
        var total = named.queryForObject("""
            select count(m.id) %s
            where (c.party_a_role = :role and c.party_a_id = :party) or (c.party_b_role = :role and c.party_b_id = :party)
            """.formatted(UNREAD_JOIN), parameters, Long.class);
        return total == null ? 0 : total;
    }
}
