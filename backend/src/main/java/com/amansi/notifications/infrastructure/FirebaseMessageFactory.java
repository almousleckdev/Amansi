package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushPlatform;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.AndroidNotification;
import com.google.firebase.messaging.ApnsConfig;
import com.google.firebase.messaging.Aps;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;
import com.google.firebase.messaging.WebpushConfig;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

final class FirebaseMessageFactory {

    private static final String ANDROID_CHANNEL = "amansi_alerts";
    private static final String IOS_DEFAULT_SOUND = "default";
    private static final String IOS_RING_SOUND = "offer_ring.caf";
    private static final int WEB_DEFAULT_TIME_TO_LIVE_SECONDS = 86_400;

    private FirebaseMessageFactory() {
    }

    static Message messageFor(String token, PushPlatform platform, PushMessage message) {
        if (message.kind() == PushAlertKind.SILENT) {
            return toAndroidWithoutText(token, message);
        }
        return switch (platform) {
            case WEB -> toWeb(token, message);
            case ANDROID -> toAndroid(token, message);
            case IOS -> toIos(token, message);
        };
    }

    private static Message toWeb(String token, PushMessage message) {
        var timeToLive = message.timeToLiveSeconds() > 0 ? message.timeToLiveSeconds() : WEB_DEFAULT_TIME_TO_LIVE_SECONDS;
        return Message.builder()
            .setToken(token)
            .putAllData(dataWithText(message))
            .setWebpushConfig(WebpushConfig.builder()
                .putHeader("TTL", Integer.toString(timeToLive))
                .putHeader("Urgency", "high")
                .build())
            .build();
    }

    private static Message toAndroid(String token, PushMessage message) {
        var android = AndroidConfig.builder().setPriority(AndroidConfig.Priority.HIGH);
        if (message.timeToLiveSeconds() > 0) {
            android.setTtl(message.timeToLiveSeconds() * 1000L);
        }
        if (message.kind() == PushAlertKind.RINGING) {
            return Message.builder()
                .setToken(token)
                .putAllData(dataWithText(message))
                .setAndroidConfig(android.build())
                .build();
        }
        android.setNotification(AndroidNotification.builder().setChannelId(ANDROID_CHANNEL).build());
        return Message.builder()
            .setToken(token)
            .setNotification(alertOf(message))
            .putAllData(message.data())
            .setAndroidConfig(android.build())
            .build();
    }

    private static Message toAndroidWithoutText(String token, PushMessage message) {
        return Message.builder()
            .setToken(token)
            .putAllData(message.data())
            .setAndroidConfig(AndroidConfig.builder()
                .setPriority(AndroidConfig.Priority.HIGH)
                .setTtl(message.timeToLiveSeconds() * 1000L)
                .build())
            .build();
    }

    private static Message toIos(String token, PushMessage message) {
        var ringing = message.kind() == PushAlertKind.RINGING;
        var aps = Aps.builder().setSound(ringing ? IOS_RING_SOUND : IOS_DEFAULT_SOUND);
        var unread = message.unread();
        if (unread != null) {
            aps.setBadge(unread);
        }
        if (ringing) {
            aps.putCustomData("interruption-level", "time-sensitive");
        }
        var apns = ApnsConfig.builder().setAps(aps.build()).putHeader("apns-priority", "10");
        var notificationId = message.data().get("notificationId");
        if (ringing && notificationId != null) {
            apns.putHeader("apns-collapse-id", notificationId);
        }
        if (message.timeToLiveSeconds() > 0) {
            apns.putHeader("apns-expiration", Long.toString(Instant.now().getEpochSecond() + message.timeToLiveSeconds()));
        }
        return Message.builder()
            .setToken(token)
            .setNotification(alertOf(message))
            .putAllData(message.data())
            .setApnsConfig(apns.build())
            .build();
    }

    private static Notification alertOf(PushMessage message) {
        return Notification.builder().setTitle(message.title()).setBody(message.body()).build();
    }

    private static Map<String, String> dataWithText(PushMessage message) {
        var data = new HashMap<>(message.data());
        data.put("title", message.title());
        data.put("body", message.body());
        return data;
    }
}
