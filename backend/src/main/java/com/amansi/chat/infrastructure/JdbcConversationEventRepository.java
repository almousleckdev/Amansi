package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ConversationEvent;
import com.amansi.chat.domain.ConversationEventRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;

@Repository
class JdbcConversationEventRepository implements ConversationEventRepository {

    private final JdbcTemplate jdbc;

    JdbcConversationEventRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void record(ConversationEvent event) {
        jdbc.update(
            "insert into chat.conversation_event (id, conversation_id, type, reason, created_at) values (?, ?, ?, ?, ?)",
            event.id(), event.conversationId(), event.type().name(), event.reason(), Timestamp.from(event.createdAt()));
    }
}
