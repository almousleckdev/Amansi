package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatImage;
import com.amansi.chat.domain.ChatImageRepository;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyRole;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcChatImageRepository implements ChatImageRepository {

    private final JdbcTemplate jdbc;

    JdbcChatImageRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void insert(ChatImage image) {
        jdbc.update("""
            insert into chat.image_upload (id, conversation_id, uploader_role, uploader_id, uploader_account_id, url, created_at)
            values (?, ?, ?, ?, ?, ?, ?)
            """,
            image.id(), image.conversationId(), image.uploader().role().name(), image.uploader().id(),
            image.uploaderAccountId(), image.url(), Timestamp.from(image.createdAt()));
    }

    @Override
    public Optional<ChatImage> consume(UUID imageId, UUID conversationId, Party uploader, Instant now) {
        return jdbc.query("""
            update chat.image_upload set used_at = ?
            where id = ? and conversation_id = ? and uploader_role = ? and uploader_id = ? and used_at is null
            returning id, conversation_id, uploader_role, uploader_id, uploader_account_id, url, created_at
            """,
            (rs, rowNum) -> new ChatImage(
                rs.getObject("id", UUID.class), rs.getObject("conversation_id", UUID.class),
                new Party(PartyRole.valueOf(rs.getString("uploader_role")), rs.getObject("uploader_id", UUID.class)),
                rs.getObject("uploader_account_id", UUID.class), rs.getString("url"),
                rs.getTimestamp("created_at").toInstant()),
            Timestamp.from(now), imageId, conversationId, uploader.role().name(), uploader.id()).stream().findFirst();
    }
}
