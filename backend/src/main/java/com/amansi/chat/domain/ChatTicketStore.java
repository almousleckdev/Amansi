package com.amansi.chat.domain;

import java.time.Duration;
import java.util.Optional;

public interface ChatTicketStore {

    String issue(ChatSocketIdentity identity, Duration lifetime);

    Optional<ChatSocketIdentity> redeem(String ticket);
}
