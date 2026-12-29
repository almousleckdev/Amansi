package com.amansi.notifications.domain;

import java.util.List;
import java.util.UUID;

public interface DeviceTokenRepository {

    void replace(DeviceToken deviceToken);

    List<DeviceToken> findByRecipient(UUID recipientId);

    void deleteByAccountId(UUID accountId);

    void deleteByAccountIdAndKind(UUID accountId, PushDeviceKind kind);

    void deleteByToken(String token);
}
