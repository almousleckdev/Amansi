package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationKind;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.Party;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcConversationRepository implements ConversationRepository {

    private static final String SELECT = "select " + ConversationRows.COLUMNS + " from chat.conversation ";
    private static final String UNREAD_FOR_SUPPORT = """
        c.kind = 'SUPPORT' and c.last_sequence > 0 and exists (
            select 1 from chat.message m
            where m.conversation_id = c.id and m.sender_role <> 'SUPPORT' and m.sequence > coalesce(
                (select s.last_read_sequence from chat.participant_state s
                 where s.conversation_id = c.id and s.party_role = 'SUPPORT'), 0))
        """;

    private final JdbcTemplate jdbc;

    JdbcConversationRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean insertIfAbsent(Conversation conversation) {
        return jdbc.update("""
            insert into chat.conversation (
                id, kind, order_id, order_reference, business_id, party_a_role, party_a_id, party_b_role, party_b_id,
                status, last_sequence, last_message_at, created_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, null, ?)
            on conflict do nothing
            """,
            conversation.id(), conversation.kind().name(), conversation.orderId(), conversation.orderReference(),
            conversation.businessId(), conversation.first().role().name(), conversation.first().id(),
            conversation.second().role().name(), conversation.second().id(), conversation.status().name(),
            Timestamp.from(conversation.createdAt())) > 0;
    }

    @Override
    public Optional<Conversation> findById(UUID id) {
        return jdbc.query(SELECT + "where id = ?", ConversationRows.MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<Conversation> findByIdForUpdate(UUID id) {
        return jdbc.query(SELECT + "where id = ? for update", ConversationRows.MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<Conversation> findOfOrder(UUID orderId, ConversationKind kind, Party first, Party second) {
        var ordered = first.role().ordinal() <= second.role().ordinal();
        var a = ordered ? first : second;
        var b = ordered ? second : first;
        return jdbc.query(
            SELECT + "where order_id = ? and kind = ? and party_a_id = ? and party_b_id = ?",
            ConversationRows.MAPPER, orderId, kind.name(), a.id(), b.id()).stream().findFirst();
    }

    @Override
    public Optional<Conversation> findRestaurantThread(UUID customerId, UUID businessId) {
        return jdbc.query(
            SELECT + "where kind = 'CUSTOMER_VENDOR' and order_id is null and party_a_id = ? and party_b_id = ?",
            ConversationRows.MAPPER, customerId, businessId).stream().findFirst();
    }

    @Override
    public List<Conversation> findRestaurantThreadsOfCustomer(UUID customerId) {
        return jdbc.query(
            SELECT + "where kind = 'CUSTOMER_VENDOR' and order_id is null and party_a_id = ?",
            ConversationRows.MAPPER, customerId);
    }

    @Override
    public Optional<Conversation> findSupportOf(Party participant) {
        return jdbc.query(
            SELECT + "where kind = 'SUPPORT' and party_a_role = ? and party_a_id = ?",
            ConversationRows.MAPPER, participant.role().name(), participant.id()).stream().findFirst();
    }

    @Override
    public List<Conversation> findOfParty(Party party, int limit) {
        return jdbc.query(
            SELECT + """
                where ((party_a_role = ? and party_a_id = ?) or (party_b_role = ? and party_b_id = ?))
                and not exists (
                    select 1 from chat.participant_state s
                    where s.conversation_id = chat.conversation.id and s.party_role = ? and s.party_id = ?
                    and s.hidden_at is not null and s.cleared_through_sequence >= chat.conversation.last_sequence)
                order by last_message_at desc nulls last, created_at desc limit ?
                """,
            ConversationRows.MAPPER, party.role().name(), party.id(), party.role().name(), party.id(),
            party.role().name(), party.id(), limit);
    }

    @Override
    public List<Conversation> findSupportThreads(boolean onlyWithUnreadForSupport, int limit, int offset) {
        var filter = onlyWithUnreadForSupport ? UNREAD_FOR_SUPPORT : "c.kind = 'SUPPORT' and c.last_sequence > 0";
        return jdbc.query(
            "select " + ConversationRows.COLUMNS + " from chat.conversation c where " + filter
                + " order by c.last_message_at desc nulls last limit ? offset ?",
            ConversationRows.MAPPER, limit, offset);
    }

    @Override
    public long countSupportThreads(boolean onlyWithUnreadForSupport) {
        var filter = onlyWithUnreadForSupport ? UNREAD_FOR_SUPPORT : "c.kind = 'SUPPORT' and c.last_sequence > 0";
        var total = jdbc.queryForObject("select count(*) from chat.conversation c where " + filter, Long.class);
        return total == null ? 0 : total;
    }

    @Override
    public long allocateSequence(UUID conversationId, Instant now) {
        var sequence = jdbc.queryForObject("""
            update chat.conversation set last_sequence = last_sequence + 1, last_message_at = ?
            where id = ? returning last_sequence
            """, Long.class, Timestamp.from(now), conversationId);
        return sequence == null ? 0 : sequence;
    }

    @Override
    public boolean suspend(UUID conversationId, Instant now) {
        return jdbc.update(
            "update chat.conversation set status = 'SUSPENDED', suspended_at = ? where id = ? and status = 'ACTIVE'",
            Timestamp.from(now), conversationId) > 0;
    }

    @Override
    public List<Conversation> suspendActiveOfOrderReference(String orderReference, Instant now) {
        return jdbc.query("""
            update chat.conversation set status = 'SUSPENDED', suspended_at = ?
            where order_reference = ? and status = 'ACTIVE'
            returning\040""" + ConversationRows.COLUMNS,
            ConversationRows.MAPPER, Timestamp.from(now), orderReference);
    }
}
