package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.PushDeviceKind;
import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.notifications.domain.PushSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;

import java.util.function.Predicate;

@Component
class PushDispatcher {

    private static final Logger LOG = LoggerFactory.getLogger(PushDispatcher.class);

    private final DeviceTokenRepository tokens;
    private final PushMessageCatalog catalog;
    private final PushSender sender;
    private final UnreadCounter unread;
    private final TokenService sessions;

    PushDispatcher(
            DeviceTokenRepository tokens, PushMessageCatalog catalog, PushSender sender, UnreadCounter unread,
            TokenService sessions) {
        this.tokens = tokens;
        this.catalog = catalog;
        this.sender = sender;
        this.unread = unread;
        this.sessions = sessions;
    }

    void push(Notification notification) {
        pushToDevices(notification, device -> true);
    }

    @Async
    void pushToPhones(Notification notification) {
        pushToDevices(notification, device -> device.platform().kind() == PushDeviceKind.PHONE);
    }

    private void pushToDevices(Notification notification, Predicate<DeviceToken> wanted) {
        try {
            var devices = tokens.findByRecipient(notification.recipientId()).stream()
                .filter(wanted).filter(this::isSignedIn).toList();
            if (devices.isEmpty()) {
                LOG.info("push {} not sent, recipient {} has no signed-in device", notification.type(), notification.recipientId());
                return;
            }
            LOG.info("push {} to {} device(s) of {}", notification.type(), devices.size(), notification.recipientId());
            devices.forEach(device -> pushTo(device, notification));
        } catch (RuntimeException failure) {
            LOG.warn("push for notification {} failed", notification.id(), failure);
        }
    }

    private boolean isSignedIn(DeviceToken device) {
        if (device.sessionId() == null) {
            return true;
        }
        try {
            return sessions.isCurrentSession(device.accountId(), ActorType.VENDOR_STAFF, device.sessionId());
        } catch (RuntimeException failure) {
            LOG.warn("the login of a device of {} could not be checked, the push is sent anyway", device.accountId(), failure);
            return true;
        }
    }

    private PushMessage messageFor(DeviceToken device, Notification notification) {
        var message = catalog.messageFor(notification, device.locale());
        if (device.platform() != PushPlatform.IOS) {
            return message;
        }
        try {
            return message.withUnread(unread.unreadOf(notification.recipientId()));
        } catch (RuntimeException failure) {
            LOG.warn("push {} is sent without the unread count", notification.id(), failure);
            return message;
        }
    }

    private void pushTo(DeviceToken device, Notification notification) {
        try {
            var outcome = sender.send(device.token(), device.platform(), messageFor(device, notification));
            LOG.info("push {} to a {} device: {}", notification.type(), device.platform(), outcome);
            if (outcome == PushOutcome.TOKEN_INVALID) {
                tokens.deleteByToken(device.token());
            }
        } catch (RuntimeException failure) {
            LOG.warn("push for notification {} to one device failed", notification.id(), failure);
        }
    }
}
