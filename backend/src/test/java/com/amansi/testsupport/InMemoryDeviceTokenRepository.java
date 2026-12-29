package com.amansi.testsupport;

import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.PushDeviceKind;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public final class InMemoryDeviceTokenRepository implements DeviceTokenRepository {

    private final List<DeviceToken> devices = new ArrayList<>();

    @Override
    public void replace(DeviceToken deviceToken) {
        deleteByToken(deviceToken.token());
        deleteByAccountIdAndKind(deviceToken.accountId(), deviceToken.platform().kind());
        devices.add(deviceToken);
    }

    @Override
    public List<DeviceToken> findByRecipient(UUID recipientId) {
        return devices.stream()
            .filter(device -> device.accountId().equals(recipientId) || recipientId.equals(device.businessId()))
            .toList();
    }

    @Override
    public void deleteByAccountId(UUID accountId) {
        devices.removeIf(existing -> existing.accountId().equals(accountId));
    }

    @Override
    public void deleteByAccountIdAndKind(UUID accountId, PushDeviceKind kind) {
        devices.removeIf(existing -> existing.accountId().equals(accountId) && existing.platform().kind() == kind);
    }

    @Override
    public void deleteByToken(String token) {
        devices.removeIf(existing -> existing.token().equals(token));
    }
}
