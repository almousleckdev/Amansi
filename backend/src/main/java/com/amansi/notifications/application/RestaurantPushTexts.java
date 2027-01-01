package com.amansi.notifications.application;

import com.amansi.notifications.domain.NotificationType;

final class RestaurantPushTexts {

    private RestaurantPushTexts() {
    }

    static LocalizedPushText of(NotificationType type) {
        return switch (type) {
            case ORDER_RIDER_ASSIGNED -> new LocalizedPushText(
                "Livreur trouvé", "Un livreur vient chercher une commande.",
                "Rider found", "A rider is coming to collect an order.");
            case ORDER_RIDER_AT_RESTAURANT -> new LocalizedPushText(
                "Le livreur est là", "Un livreur attend une commande chez vous.",
                "The rider is here", "A rider is waiting for an order at your restaurant.");
            case ORDER_HANDED_TO_RIDER -> new LocalizedPushText(
                "Commande partie", "Le livreur a récupéré une commande.",
                "Order on its way", "The rider has collected an order.");
            case ORDER_REACHED_CUSTOMER -> new LocalizedPushText(
                "Commande livrée", "Une commande a été livrée au client.",
                "Order delivered", "An order was delivered to the customer.");
            case ORDER_RIDER_LEFT -> new LocalizedPushText(
                "Livreur indisponible", "Un livreur a abandonné une commande. Nous en cherchons un autre.",
                "Rider unavailable", "A rider gave up an order. We are looking for another one.");
            case ORDER_RIDER_NOT_FOUND -> new LocalizedPushText(
                "Aucun livreur trouvé", "Une commande prête attend un livreur. Naddina est prévenu.",
                "No rider found", "A ready order is waiting for a rider. Naddina has been told.");
            case ORDER_UNANSWERED -> new LocalizedPushText(
                "Commande annulée sans réponse", "Une commande est restée sans réponse et a été annulée.",
                "Order cancelled without an answer", "An order got no answer in time and was cancelled.");
            case BOOKING_CHANGED_BY_CUSTOMER -> new LocalizedPushText(
                "Réservation modifiée", "Un client a modifié sa réservation. Répondez-lui.",
                "Booking changed", "A customer changed their booking. Please answer it.");
            case BOOKING_CANCELLED_BY_CUSTOMER -> new LocalizedPushText(
                "Réservation annulée", "Un client a annulé sa réservation.",
                "Booking cancelled", "A customer cancelled their booking.");
            case BOOKING_STILL_WAITING -> new LocalizedPushText(
                "Réservation en attente", "Une demande de table attend votre réponse.",
                "Booking waiting", "A table request is waiting for your answer.");
            case BOOKING_CONFIRMED_BY_CUSTOMER -> new LocalizedPushText(
                "Client confirmé", "Un client confirme qu'il vient.",
                "Customer confirmed", "A customer confirmed that they are coming.");
            case BOOKING_DAY_SUMMARY -> new LocalizedPushText(
                "Réservations du jour", "Des clients ont réservé aujourd'hui. Ouvrez l'agenda.",
                "Today's bookings", "Customers have booked for today. Open the agenda.");
            case BOOKING_IN_ONE_HOUR -> new LocalizedPushText(
                "Réservation dans une heure", "Préparez la table.",
                "Booking in one hour", "Get the table ready.");
            case BOOKING_ATTENDANCE_DUE -> new LocalizedPushText(
                "Le client est-il arrivé ?", "Indiquez s'il est arrivé ou s'il n'est pas venu.",
                "Has the customer arrived?", "Mark them as arrived or as a no-show.");
            case SUBSCRIPTION_DUE_SOON -> new LocalizedPushText(
                "Abonnement bientôt à payer", "Votre abonnement arrive à échéance.",
                "Subscription due soon", "Your subscription payment is due soon.");
            case SUBSCRIPTION_OVERDUE -> new LocalizedPushText(
                "Abonnement à payer", "Payez votre abonnement pour ne pas être suspendu.",
                "Subscription payment due", "Pay your subscription to avoid being suspended.");
            case BUSINESS_APPROVED -> new LocalizedPushText(
                "Restaurant accepté", "Bienvenue ! Votre restaurant peut recevoir des commandes.",
                "Restaurant approved", "Welcome! Your restaurant can receive orders.");
            case BUSINESS_REJECTED -> new LocalizedPushText(
                "Demande refusée", "Ouvrez l'application pour voir la raison.",
                "Application declined", "Open the app to see the reason.");
            case BUSINESS_SUSPENDED -> new LocalizedPushText(
                "Restaurant suspendu", "Ouvrez l'application pour voir la raison.",
                "Restaurant suspended", "Open the app to see the reason.");
            case BUSINESS_REACTIVATED -> new LocalizedPushText(
                "Restaurant réactivé", "Votre restaurant est de nouveau visible par les clients.",
                "Restaurant reactivated", "Customers can see your restaurant again.");
            case BUSINESS_DEACTIVATED -> new LocalizedPushText(
                "Restaurant désactivé", "Ouvrez l'application pour voir la raison.",
                "Restaurant deactivated", "Open the app to see the reason.");
            case OFFER_APPROVED -> new LocalizedPushText(
                "Offre acceptée", "Votre offre a été acceptée.",
                "Offer approved", "Your offer was approved.");
            case OFFER_REJECTED -> new LocalizedPushText(
                "Offre refusée", "Ouvrez l'application pour voir la raison.",
                "Offer declined", "Open the app to see the reason.");
            case OFFER_PAUSED -> new LocalizedPushText(
                "Offre mise en pause", "Ouvrez l'application pour voir la raison.",
                "Offer paused", "Open the app to see the reason.");
            default -> throw new IllegalArgumentException("not a restaurant notification: " + type);
        };
    }
}
