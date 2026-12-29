package com.amansi.notifications.application;

import com.amansi.notifications.domain.CallDeviceRepository;
import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.OrderActivityRepository;
import com.amansi.notifications.domain.PushPlatform;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class DeviceTokenService {

    private final DeviceTokenRepository tokens;
    private final CallDeviceRepository callDevices;
    private final OrderActivityRepository activities;
    private final Clock clock;

    public DeviceTokenService(
            DeviceTokenRepository tokens, CallDeviceRepository callDevices, OrderActivityRepository activities, Clock clock) {
        this.tokens = tokens;
        this.callDevices = callDevices;
        this.activities = activities;
        this.clock = clock;
    }

    @Transactional
    public void register(UUID accountId, String token, PushPlatform platform, String locale) {
        tokens.replace(new DeviceToken(accountId, null, token, platform, locale, clock.instant()));
    }

    @Transactional
    public void registerForBusiness(UUID accountId, UUID businessId, String token, PushPlatform platform, String locale) {
        tokens.replace(new DeviceToken(accountId, businessId, token, platform, locale, clock.instant()));
    }

    @Transactional
    public void unregister(UUID accountId) {
        tokens.deleteByAccountId(accountId);
        callDevices.deleteByAccountId(accountId);
        activities.deleteByAccountId(accountId);
    }
}
