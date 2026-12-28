package com.amansi.calls.domain;

import java.util.Optional;
import java.util.UUID;

public interface RoomEventVerifier {

    Optional<UUID> callIn(byte[] body, String authorization);
}
