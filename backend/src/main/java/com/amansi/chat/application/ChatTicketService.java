package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.realtime.SocketTicketService;
import org.springframework.stereotype.Service;

@Service
public class ChatTicketService {

    static final String SCOPE = "chat";

    private final SocketTicketService tickets;

    ChatTicketService(SocketTicketService tickets) {
        this.tickets = tickets;
    }

    public ChatTicket issue(ChatActor actor, ActorType actorType) {
        var party = actor.party();
        var ticket = tickets.issue(SCOPE, actorType.name(), actor.accountId(), party.role().name(), party.id());
        return new ChatTicket(ticket.value(), ticket.expiresInSeconds(), party.topic());
    }
}
