package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.notifications.domain.PushSender;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.AndroidNotification;
import com.google.firebase.messaging.ApnsConfig;
import com.google.firebase.messaging.Aps;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.MessagingErrorCode;
import com.google.firebase.messaging.WebpushConfig;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.time.Instant;
import java.util.HashMap;
import java.util.Set;

class FirebasePushSender implements PushSender {

    private static final Logger LOG = LoggerFactory.getLogger(FirebasePushSender.class);
    private static final String ANDROID_CHANNEL = "amansi_alerts";
    private static final int WEB_DEFAULT_TIME_TO_LIVE_SECONDS = 86_400;
    private static final Set<MessagingErrorCode> DEAD_TOKEN_ERRORS = Set.of(
        MessagingErrorCode.UNREGISTERED, MessagingErrorCode.SENDER_ID_MISMATCH);

    private final FirebaseMessaging messaging;

    FirebasePushSender(FirebaseMessaging messaging) {
        this.messaging = messaging;
    }

    @Override
    public PushOutcome send(String token, PushPlatform platform, PushMessage message) {
        try {
            messaging.send(platform == PushPlatform.WEB ? toWeb(token, message) : toMobile(token, message));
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

    private static Message toWeb(String token, PushMessage message) {
        var data = new HashMap<>(message.data());
        data.put("title", message.title());
        data.put("body", message.body());
        var timeToLive = message.timeToLiveSeconds() > 0 ? message.timeToLiveSeconds() : WEB_DEFAULT_TIME_TO_LIVE_SECONDS;
        return Message.builder()
            .setToken(token)
            .putAllData(data)
            .setWebpushConfig(WebpushConfig.builder()
                .putHeader("TTL", Integer.toString(timeToLive))
                .putHeader("Urgency", "high")
                .build())
            .build();
    }

    private static Message toMobile(String token, PushMessage message) {
        var android = AndroidConfig.builder()
            .setPriority(AndroidConfig.Priority.HIGH)
            .setNotification(AndroidNotification.builder().setChannelId(ANDROID_CHANNEL).build());
        var apns = ApnsConfig.builder()
            .setAps(Aps.builder().setSound("default").build())
            .putHeader("apns-priority", "10");
        if (message.timeToLiveSeconds() > 0) {
            android.setTtl(message.timeToLiveSeconds() * 1000L);
            apns.putHeader("apns-expiration", Long.toString(Instant.now().getEpochSecond() + message.timeToLiveSeconds()));
        }
        return Message.builder()
            .setToken(token)
            .setNotification(com.google.firebase.messaging.Notification.builder()
                .setTitle(message.title()).setBody(message.body()).build())
            .putAllData(message.data())
            .setAndroidConfig(android.build())
            .setApnsConfig(apns.build())
            .build();
    }
}
