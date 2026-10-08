package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationKind;
import com.amansi.chat.domain.ConversationStatus;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyRole;
import org.springframework.jdbc.core.RowMapper;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;

final class ConversationRows {

    static final String COLUMNS = """
        id, kind, order_id, order_reference, business_id, party_a_role, party_a_id, party_b_role, party_b_id, status,
        last_sequence, last_message_at, created_at, suspended_at
        """;

    static final RowMapper<Conversation> MAPPER = ConversationRows::map;

    private ConversationRows() {
    }

    private static Conversation map(ResultSet rs, int rowNum) throws SQLException {
        var lastMessageAt = rs.getTimestamp("last_message_at");
        var suspendedAt = rs.getTimestamp("suspended_at");
        return Conversation.reconstitute(
            rs.getObject("id", UUID.class), ConversationKind.valueOf(rs.getString("kind")),
            rs.getObject("order_id", UUID.class), rs.getString("order_reference"), rs.getObject("business_id", UUID.class),
            new Party(PartyRole.valueOf(rs.getString("party_a_role")), rs.getObject("party_a_id", UUID.class)),
            new Party(PartyRole.valueOf(rs.getString("party_b_role")), rs.getObject("party_b_id", UUID.class)),
            ConversationStatus.valueOf(rs.getString("status")), rs.getLong("last_sequence"),
            lastMessageAt == null ? null : lastMessageAt.toInstant(), rs.getTimestamp("created_at").toInstant(),
            suspendedAt == null ? null : suspendedAt.toInstant());
    }
}
