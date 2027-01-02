package com.amansi.notifications.application;

import com.amansi.notifications.domain.NotificationType;

final class LoyaltyPushTexts {

    private LoyaltyPushTexts() {
    }

    static LocalizedPushText of(NotificationType type) {
        return switch (type) {
            case LOYALTY_GIFT_WON -> new LocalizedPushText(
                "Votre carte est pleine", "Un plat vous est offert. Ouvrez l'application pour le voir.",
                "Your card is full", "You won a free dish. Open the app to see it.");
            case LOYALTY_GIFT_ENDS_SOON -> new LocalizedPushText(
                "Votre plat offert expire bientôt", "Profitez-en dans les 7 jours.",
                "Your free dish ends soon", "Enjoy it within 7 days.");
            default -> throw new IllegalArgumentException("not a loyalty notification: " + type);
        };
    }
}
