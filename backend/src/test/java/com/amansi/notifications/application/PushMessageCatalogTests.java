package com.amansi.notifications.application;

import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.notifications.domain.PushAlertKind;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class PushMessageCatalogTests {

    private final PushMessageCatalog catalog = new PushMessageCatalog();

    private static Notification notification(NotificationType type, Map<String, String> params) {
        return Notification.create(UUID.randomUUID(), type, params, Instant.parse("2026-10-07T12:00:00Z"));
    }

    @ParameterizedTest
    @EnumSource(NotificationType.class)
    void everyNotificationTypeHasAFrenchAndAnEnglishText(NotificationType type) {
        var notification = notification(type, Map.of());

        var french = catalog.messageFor(notification, "fr");
        var english = catalog.messageFor(notification, "en");

        assertThat(french.title()).isNotBlank();
        assertThat(french.body()).isNotBlank();
        assertThat(english.title()).isNotBlank();
        assertThat(english.body()).isNotBlank();
        assertThat(french.title()).isNotEqualTo(english.title());
    }

    @Test
    void theLanguageComesFromTheFirstTwoLettersOfTheDeviceLocale() {
        var notification = notification(NotificationType.ORDER_ACCEPTED, Map.of());

        assertThat(catalog.messageFor(notification, "en-US").title()).isEqualTo("Order accepted");
        assertThat(catalog.messageFor(notification, "EN_gb").title()).isEqualTo("Order accepted");
        assertThat(catalog.messageFor(notification, "fr").title()).isEqualTo("Commande acceptée");
    }

    @Test
    void anUnknownLanguageFallsBackToFrench() {
        var notification = notification(NotificationType.ORDER_ACCEPTED, Map.of());

        assertThat(catalog.messageFor(notification, "xx").title()).isEqualTo("Commande acceptée");
        assertThat(catalog.messageFor(notification, "").title()).isEqualTo("Commande acceptée");
    }

    @Test
    void onlyADeliveryOfferRingsAndItExpiresWithTheOffer() {
        var offer = catalog.messageFor(notification(NotificationType.NEW_DELIVERY_OFFER, Map.of("ringSeconds", "28")), "fr");
        var delivered = catalog.messageFor(notification(NotificationType.ORDER_DELIVERED, Map.of()), "fr");

        assertThat(offer.kind()).isEqualTo(PushAlertKind.RINGING);
        assertThat(offer.timeToLiveSeconds()).isEqualTo(28);
        assertThat(offer.data()).containsEntry("ringSeconds", "28");
        assertThat(delivered.kind()).isEqualTo(PushAlertKind.STANDARD);
        assertThat(delivered.timeToLiveSeconds()).isZero();
    }

    @Test
    void aSubscriptionAlertOpensTheSubscriptionPageOfThePanel() {
        assertThat(catalog.messageFor(notification(NotificationType.SUBSCRIPTION_DUE_SOON, Map.of()), "fr").data())
            .containsEntry("path", "/finance/subscription");
    }

    @Test
    void anAnsweredOfferOpensTheListItBelongsTo() {
        assertThat(catalog.messageFor(notification(NotificationType.OFFER_APPROVED, Map.of("kind", "PROMOTION")), "fr").data())
            .containsEntry("path", "/promotions/offers");
        assertThat(catalog.messageFor(notification(NotificationType.OFFER_REJECTED, Map.of("kind", "COUPON")), "fr").data())
            .containsEntry("path", "/promotions/coupons");
    }

    @Test
    void theLockScreenNeverShowsNamesAddressesReasonsOrAmounts() {
        var params = Map.of(
            "businessName", "Chez Fatou", "orderReference", "AMS-4587ABCD", "reason", "Out of rice",
            "pickupName", "Le Jardin", "amountMinorUnits", "1850");

        for (var type : NotificationType.values()) {
            var message = catalog.messageFor(notification(type, params), "en");

            assertThat(message.title() + " " + message.body())
                .doesNotContain("Chez Fatou").doesNotContain("AMS-4587ABCD").doesNotContain("Out of rice")
                .doesNotContain("Le Jardin").doesNotContain("1850");
            assertThat(message.data().keySet()).contains("type", "notificationId")
                .isSubsetOf("type", "notificationId", "path", "conversationId");
        }
    }

    @Test
    void restaurantAndAdminPushesCarryThePageToOpenAndOthersDoNot() {
        assertThat(catalog.messageFor(notification(NotificationType.NEW_ORDER, Map.of()), "en").data())
            .containsEntry("path", "/orders/active");
        assertThat(catalog.messageFor(notification(NotificationType.DELIVERY_CODE_LOCKED, Map.of()), "en").data())
            .containsEntry("path", "/delivery/live");
        assertThat(catalog.messageFor(notification(NotificationType.DISPATCH_FAILED, Map.of()), "en").data())
            .containsEntry("path", "/delivery/live");
        assertThat(catalog.messageFor(notification(NotificationType.DELIVERY_CODE_LOCKED, Map.of("deliveryId", "d-1")), "en").data())
            .containsEntry("path", "/deliveries?delivery=d-1");
        assertThat(catalog.messageFor(notification(NotificationType.ORDER_ACCEPTED, Map.of()), "en").data())
            .doesNotContainKey("path");
    }
}
