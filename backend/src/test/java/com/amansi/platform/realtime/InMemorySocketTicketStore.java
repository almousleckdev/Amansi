package com.amansi.platform.realtime;

import java.time.Duration;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

final class InMemorySocketTicketStore implements SocketTicketStore {

    private final Map<String, SocketIdentity> tickets = new ConcurrentHashMap<>();

    @Override
    public String issue(SocketIdentity identity, Duration lifetime) {
        var ticket = UUID.randomUUID().toString();
        tickets.put(ticket, identity);
        return ticket;
    }

    @Override
    public Optional<SocketIdentity> redeem(String ticket) {
        return Optional.ofNullable(tickets.remove(ticket));
    }
}
