package com.amansi.testsupport;

import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public final class InMemoryDeviceTokenRepository implements DeviceTokenRepository {

    private final Map<UUID, DeviceToken> byAccount = new HashMap<>();

    @Override
    public void replace(DeviceToken deviceToken) {
        byAccount.values().removeIf(existing -> existing.token().equals(deviceToken.token()));
        byAccount.put(deviceToken.accountId(), deviceToken);
    }

    @Override
    public List<DeviceToken> findByRecipient(UUID recipientId) {
        return byAccount.values().stream()
            .filter(device -> device.accountId().equals(recipientId) || recipientId.equals(device.businessId()))
            .toList();
    }

    @Override
    public void deleteByAccountId(UUID accountId) {
        byAccount.remove(accountId);
    }

    @Override
    public void deleteByToken(String token) {
        byAccount.values().removeIf(existing -> existing.token().equals(token));
    }
}
