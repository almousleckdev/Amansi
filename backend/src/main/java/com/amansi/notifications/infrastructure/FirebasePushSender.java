package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.notifications.domain.PushSender;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.MessagingErrorCode;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.Set;

class FirebasePushSender implements PushSender {

    private static final Logger LOG = LoggerFactory.getLogger(FirebasePushSender.class);
    private static final Set<MessagingErrorCode> DEAD_TOKEN_ERRORS = Set.of(
        MessagingErrorCode.UNREGISTERED, MessagingErrorCode.SENDER_ID_MISMATCH);

    private final FirebaseMessaging messaging;

    FirebasePushSender(FirebaseMessaging messaging) {
        this.messaging = messaging;
    }

    @Override
    public PushOutcome send(String token, PushPlatform platform, PushMessage message) {
        try {
            messaging.send(FirebaseMessageFactory.messageFor(token, platform, message));
            return PushOutcome.DELIVERED;
        } catch (FirebaseMessagingException failure) {
            if (failure.getMessagingErrorCode() != null && DEAD_TOKEN_ERRORS.contains(failure.getMessagingErrorCode())) {
                return PushOutcome.TOKEN_INVALID;
            }
            LOG.warn("firebase refused a push: {}", failure.getMessagingErrorCode(), failure);
            return PushOutcome.FAILED;
        } catch (RuntimeException failure) {
            LOG.warn("firebase push failed", failure);
            return PushOutcome.FAILED;
        }
    }
}
