package com.amansi.notifications.domain;

import java.util.Optional;
import java.util.UUID;

public interface CallDeviceRepository {

    void replace(CallDevice device);

    Optional<CallDevice> findByAccountId(UUID accountId);

    void deleteByAccountId(UUID accountId);

    void deleteByToken(String token);
}
