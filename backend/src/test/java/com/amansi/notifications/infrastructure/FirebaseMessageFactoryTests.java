package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushPlatform;
import com.google.api.client.json.gson.GsonFactory;
import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class FirebaseMessageFactoryTests {

    private static final PushMessage OFFER = new PushMessage(
        "Nouvelle livraison", "Répondez vite.", Map.of("type", "NEW_DELIVERY_OFFER", "ringSeconds", "30"), 30,
        PushAlertKind.RINGING);
    private static final PushMessage ACCEPTED = new PushMessage(
        "Commande acceptée", "Le restaurant a accepté.", Map.of("type", "ORDER_ACCEPTED"), 0, PushAlertKind.STANDARD);

    private static String json(PushPlatform platform, PushMessage message) throws IOException {
        return GsonFactory.getDefaultInstance().toString(FirebaseMessageFactory.messageFor("token", platform, message));
    }

    @Test
    void anOfferReachesAndroidAsAnUrgentDataMessageSoTheAppItselfRings() throws IOException {
        assertThat(json(PushPlatform.ANDROID, OFFER))
            .contains("\"priority\":\"high\"").contains("\"ttl\":\"30s\"")
            .contains("\"title\":\"Nouvelle livraison\"").contains("\"ringSeconds\":\"30\"")
            .doesNotContain("\"notification\"");
    }

    @Test
    void anOfferRingsOnAnIphoneWithTheRingSoundAsATimeSensitiveAlert() throws IOException {
        assertThat(json(PushPlatform.IOS, OFFER))
            .contains("\"sound\":\"offer_ring.caf\"").contains("\"interruption-level\":\"time-sensitive\"")
            .contains("\"apns-expiration\"").contains("\"notification\"");
    }

    @Test
    void aRepeatedRingReplacesTheEarlierOneOnAnIphone() throws IOException {
        var order = new PushMessage(
            "Nouvelle commande", "Vous avez reçu une nouvelle commande.",
            Map.of("type", "NEW_ORDER", "notificationId", "n-1", "ringSeconds", "900"), 900, PushAlertKind.RINGING);

        assertThat(json(PushPlatform.IOS, order)).contains("\"apns-collapse-id\":\"n-1\"");
        assertThat(json(PushPlatform.IOS, ACCEPTED)).doesNotContain("apns-collapse-id");
    }

    @Test
    void otherMessagesKeepTheNormalAlert() throws IOException {
        assertThat(json(PushPlatform.ANDROID, ACCEPTED))
            .contains("\"channel_id\":\"amansi_alerts\"").contains("\"title\":\"Commande acceptée\"");
        assertThat(json(PushPlatform.IOS, ACCEPTED))
            .contains("\"sound\":\"default\"").doesNotContain("time-sensitive").doesNotContain("apns-expiration");
    }

    @Test
    void anIphoneShowsTheUnreadNumberOnTheAppIcon() throws IOException {
        assertThat(json(PushPlatform.IOS, ACCEPTED.withUnread(3))).contains("\"badge\":3");
        assertThat(json(PushPlatform.IOS, ACCEPTED)).doesNotContain("badge");
        assertThat(json(PushPlatform.ANDROID, ACCEPTED.withUnread(3))).doesNotContain("badge");
    }

    @Test
    void aCallReachesAndroidWithoutAnyTextSoTheAppShowsItsOwnCallScreen() throws IOException {
        var call = new PushMessage("", "", Map.of("type", "INCOMING_CALL", "callId", "1"), 45, PushAlertKind.SILENT);

        assertThat(json(PushPlatform.ANDROID, call))
            .contains("\"priority\":\"high\"").contains("\"ttl\":\"45s\"").contains("\"callId\":\"1\"")
            .doesNotContain("\"notification\"").doesNotContain("\"title\"").doesNotContain("\"body\"");
    }
}
