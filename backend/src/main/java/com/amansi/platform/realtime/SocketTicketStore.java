package com.amansi.platform.realtime;

import java.time.Duration;
import java.util.Optional;

public interface SocketTicketStore {

    String issue(SocketIdentity identity, Duration lifetime);

    Optional<SocketIdentity> redeem(String ticket);
}
