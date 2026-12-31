package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.SessionId;
import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.notifications.domain.CallDeviceRepository;
import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.ProgressActivityRepository;
import com.amansi.notifications.domain.PushDeviceKind;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.platform.api.SessionReplacedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Optional;
import java.util.UUID;

@Service
public class DeviceTokenService {

    private final DeviceTokenRepository tokens;
    private final CallDeviceRepository callDevices;
    private final ProgressActivityRepository activities;
    private final Clock clock;

    public DeviceTokenService(
            DeviceTokenRepository tokens, CallDeviceRepository callDevices, ProgressActivityRepository activities, Clock clock) {
        this.tokens = tokens;
        this.callDevices = callDevices;
        this.activities = activities;
        this.clock = clock;
    }

    @Transactional
    public void register(UUID accountId, String token, PushPlatform platform, String locale) {
        tokens.deleteByAccountId(accountId);
        tokens.replace(new DeviceToken(accountId, null, token, platform, locale, clock.instant()));
    }

    @Transactional
    public void registerForBusiness(
            AuthenticatedToken staff, UUID businessId, String token, PushPlatform platform, String locale) {
        var sessionId = Optional.ofNullable(staff.session()).map(SessionId::value).orElseThrow(SessionReplacedException::new);
        tokens.replace(new DeviceToken(staff.accountId(), businessId, sessionId, token, platform, locale, clock.instant()));
    }

    @Transactional
    public void unregisterFromBusiness(AuthenticatedToken staff) {
        tokens.deleteByAccountIdAndKind(
            staff.accountId(), staff.slot() == SessionSlot.PHONE ? PushDeviceKind.PHONE : PushDeviceKind.BROWSER);
    }

    @Transactional
    public void unregister(UUID accountId) {
        tokens.deleteByAccountId(accountId);
        callDevices.deleteByAccountId(accountId);
        activities.deleteByAccountId(accountId);
    }
}
