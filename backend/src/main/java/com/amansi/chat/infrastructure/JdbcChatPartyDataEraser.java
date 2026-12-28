package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatPartyDataEraser;
import com.amansi.chat.domain.PartyRole;
import com.amansi.platform.storage.StoredFileRemover;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
class JdbcChatPartyDataEraser implements ChatPartyDataEraser {

    private static final String PARTY_CONVERSATIONS =
        "select id from chat.conversation where (party_a_role = ? and party_a_id = ?) or (party_b_role = ? and party_b_id = ?)";
    private static final List<String> CONVERSATION_TABLES =
        List.of("chat.message", "chat.participant_state", "chat.conversation_event", "chat.image_upload", "chat.voice_upload");

    private final JdbcTemplate jdbc;
    private final StoredFileRemover fileRemover;

    JdbcChatPartyDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc, StoredFileRemover fileRemover) {
        this.jdbc = jdbc;
        this.fileRemover = fileRemover;
    }

    @Override
    public void eraseFor(PartyRole role, UUID partyId) {
        var roleName = role.name();
        removeStoredFiles(roleName, partyId);
        for (var table : CONVERSATION_TABLES) {
            jdbc.update(
                "delete from " + table + " where conversation_id in (" + PARTY_CONVERSATIONS + ")",
                roleName, partyId, roleName, partyId);
        }
        jdbc.update(
            "delete from chat.conversation where (party_a_role = ? and party_a_id = ?) or (party_b_role = ? and party_b_id = ?)",
            roleName, partyId, roleName, partyId);
    }

    private void removeStoredFiles(String roleName, UUID partyId) {
        var urls = jdbc.queryForList(
            """
            select image_url from chat.message
            where image_url is not null and conversation_id in (%s)
            union
            select url from chat.image_upload where conversation_id in (%s)
            union
            select url from chat.voice_upload where conversation_id in (%s)
            """.formatted(PARTY_CONVERSATIONS, PARTY_CONVERSATIONS, PARTY_CONVERSATIONS),
            String.class, roleName, partyId, roleName, partyId, roleName, partyId, roleName, partyId, roleName, partyId,
            roleName, partyId);
        urls.forEach(fileRemover::remove);
    }
}
