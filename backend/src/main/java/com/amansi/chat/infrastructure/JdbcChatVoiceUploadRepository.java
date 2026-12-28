package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatVoiceUpload;
import com.amansi.chat.domain.ChatVoiceUploadRepository;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.VoiceNote;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcChatVoiceUploadRepository implements ChatVoiceUploadRepository {

    private final JdbcTemplate jdbc;

    JdbcChatVoiceUploadRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void insert(ChatVoiceUpload upload) {
        jdbc.update("""
            insert into chat.voice_upload (
                id, conversation_id, uploader_role, uploader_id, uploader_account_id, url, duration_ms, created_at)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            upload.id(), upload.conversationId(), upload.uploader().role().name(), upload.uploader().id(),
            upload.uploaderAccountId(), upload.voice().url(), upload.voice().duration().toMillis(),
            Timestamp.from(upload.createdAt()));
    }

    @Override
    public Optional<VoiceNote> consume(UUID voiceId, UUID conversationId, Party uploader, Instant now) {
        return jdbc.query("""
            update chat.voice_upload set used_at = ?
            where id = ? and conversation_id = ? and uploader_role = ? and uploader_id = ? and used_at is null
            returning url, duration_ms
            """,
            (rs, rowNum) -> new VoiceNote(rs.getString("url"), Duration.ofMillis(rs.getLong("duration_ms"))),
            Timestamp.from(now), voiceId, conversationId, uploader.role().name(), uploader.id()).stream().findFirst();
    }
}
