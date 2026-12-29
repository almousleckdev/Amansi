package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ParticipantStateRepository;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyRole;
import com.amansi.notifications.application.UnreadChatCounter;
import org.springframework.stereotype.Component;

import java.util.UUID;
import java.util.stream.Stream;

@Component
class PartyUnreadChatCounter implements UnreadChatCounter {

    private final ParticipantStateRepository states;

    PartyUnreadChatCounter(ParticipantStateRepository states) {
        this.states = states;
    }

    @Override
    public long unreadOf(UUID accountId) {
        return Stream.of(PartyRole.CUSTOMER, PartyRole.RIDER)
            .mapToLong(role -> states.totalUnread(new Party(role, accountId)))
            .sum();
    }
}
