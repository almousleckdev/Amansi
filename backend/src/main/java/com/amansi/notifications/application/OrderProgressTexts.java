package com.amansi.notifications.application;

import com.amansi.deliverydispatch.application.ArrivalWindow;
import com.amansi.notifications.domain.OrderProgressStage;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.time.format.DateTimeFormatter;

@Component
class OrderProgressTexts {

    private static final DateTimeFormatter HOUR =
        DateTimeFormatter.ofPattern("HH:mm").withZone(BookingLocationQueryService.operatingZone());

    String titleOf(OrderProgressStage stage, String businessName, String language) {
        return textOf(stage, businessName).title(language);
    }

    @Nullable String detailOf(
            OrderProgressStage stage, String businessName, @Nullable Instant readyAt, @Nullable ArrivalWindow arrival,
            String language) {
        if (stage == OrderProgressStage.COOKING && readyAt != null) {
            return ("en".equals(language) ? "Ready around " : "Prête vers ") + HOUR.format(readyAt);
        }
        if (stage == OrderProgressStage.RIDER_COMING && arrival != null) {
            var window = HOUR.format(arrival.earliest()) + " – " + HOUR.format(arrival.latest());
            return "en".equals(language) ? "Estimated arrival " + window : "Arrivée estimée " + window;
        }
        var detail = textOf(stage, businessName).body(language);
        return detail.isEmpty() ? null : detail;
    }

    private static LocalizedPushText textOf(OrderProgressStage stage, String businessName) {
        return switch (stage) {
            case COOKING -> new LocalizedPushText(
                "Le chef de " + businessName + " cuisine", "", "The chef at " + businessName + " is cooking", "");
            case FINDING_RIDER -> new LocalizedPushText(
                "Votre commande est prête", "Nous cherchons un livreur",
                "Your order is ready", "We are looking for a rider");
            case RIDER_TO_RESTAURANT -> new LocalizedPushText(
                "Le livreur va au restaurant", businessName, "The rider is going to the restaurant", businessName);
            case RIDER_AT_RESTAURANT -> new LocalizedPushText(
                "Le livreur est au restaurant", businessName, "The rider is at the restaurant", businessName);
            case RIDER_COMING -> new LocalizedPushText(
                "Votre commande arrive", businessName, "Your order is on its way", businessName);
            case RIDER_ARRIVED -> new LocalizedPushText(
                "Le livreur est arrivé", "Donnez-lui votre code de livraison",
                "Your rider has arrived", "Give them your delivery code");
            case CLOSED -> new LocalizedPushText("Commande terminée", "", "Order closed", "");
        };
    }
}
