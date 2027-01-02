package com.amansi.notifications.application;

import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushMessage;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Locale;
import java.util.Optional;

@Component
class PushMessageCatalog {

    static final String RING_SECONDS = "ringSeconds";
    private static final String DEFAULT_LANGUAGE = "fr";

    PushMessage messageFor(Notification notification, String locale) {
        var text = textOf(notification.type());
        var language = languageOf(locale);
        var ringSeconds = notification.params().get(RING_SECONDS);
        var data = new HashMap<String, String>();
        data.put("type", notification.type().name());
        data.put("notificationId", notification.id().toString());
        pathOf(notification.type()).ifPresent(path -> data.put("path", path));
        var conversationId = notification.params().get("conversationId");
        if (conversationId != null) {
            data.put("conversationId", conversationId);
            data.put("path", "/chat?conversation=" + conversationId);
        }
        var orderId = notification.params().get("orderId");
        if (orderId != null) {
            data.put("orderId", orderId);
        }
        var bookingId = notification.params().get("bookingId");
        if (bookingId != null) {
            data.put("bookingId", bookingId);
        }
        var visitId = notification.params().get("visitId");
        if (visitId != null) {
            data.put("visitId", visitId);
        }
        var locationId = notification.params().get("locationId");
        if (locationId != null) {
            data.put("locationId", locationId);
        }
        var lockedDeliveryId = notification.params().get("deliveryId");
        if (notification.type() == NotificationType.DELIVERY_CODE_LOCKED && lockedDeliveryId != null) {
            data.put("path", "/deliveries?delivery=" + lockedDeliveryId);
        }
        if (pathOf(notification.type()).filter("/promotions/offers"::equals).isPresent()
                && "COUPON".equals(notification.params().get("kind"))) {
            data.put("path", "/promotions/coupons");
        }
        if (ringSeconds == null) {
            return new PushMessage(text.title(language), text.body(language), data, 0, PushAlertKind.STANDARD);
        }
        data.put(RING_SECONDS, ringSeconds);
        return new PushMessage(
            text.title(language), text.body(language), data, Integer.parseInt(ringSeconds), PushAlertKind.RINGING);
    }

    static Optional<String> pathOf(NotificationType type) {
        return switch (type) {
            case NEW_ORDER, ORDER_RIDER_ASSIGNED, ORDER_RIDER_AT_RESTAURANT, ORDER_RIDER_LEFT, ORDER_RIDER_NOT_FOUND ->
                Optional.of("/orders/active");
            case ORDER_CANCELLED_BY_CUSTOMER, ORDER_HANDED_TO_RIDER, ORDER_REACHED_CUSTOMER, ORDER_UNANSWERED ->
                Optional.of("/orders/history");
            case NEW_BOOKING_REQUEST, BOOKING_CHANGED_BY_CUSTOMER, BOOKING_CANCELLED_BY_CUSTOMER, BOOKING_STILL_WAITING,
                BOOKING_CONFIRMED_BY_CUSTOMER, BOOKING_DAY_SUMMARY, BOOKING_IN_ONE_HOUR, BOOKING_ATTENDANCE_DUE,
                PARTY_REQUESTED, PARTY_STILL_WAITING, PARTY_ACCEPTED, PARTY_CANCELLED ->
                Optional.of("/bookings");
            case REVIEW_RECEIVED -> Optional.of("/reviews");
            case OFFER_APPROVED, OFFER_REJECTED, OFFER_PAUSED -> Optional.of("/promotions/offers");
            case SUBSCRIPTION_LAPSED, SUBSCRIPTION_PAYMENT_RECORDED, SUBSCRIPTION_DUE_SOON, SUBSCRIPTION_OVERDUE ->
                Optional.of("/finance/subscription");
            case DELIVERY_CODE_LOCKED, DISPATCH_FAILED -> Optional.of("/delivery/live");
            default -> Optional.empty();
        };
    }

    private static String languageOf(String locale) {
        var language = locale.toLowerCase(Locale.ROOT);
        return language.length() >= 2 ? language.substring(0, 2) : DEFAULT_LANGUAGE;
    }

    static LocalizedPushText textOf(NotificationType type) {
        return switch (type) {
            case NEW_DELIVERY_OFFER -> text(
                "Nouvelle livraison", "Une livraison vous attend. Répondez vite.",
                "New delivery", "A delivery is waiting for you. Reply quickly.");
            case EARNING_ADDED -> text(
                "Gain ajouté", "Un gain a été ajouté à votre compte.",
                "Earning added", "An earning was added to your account.");
            case TIP_RECEIVED -> text(
                "Pourboire reçu", "Un client vous a laissé un pourboire.",
                "Tip received", "A customer left you a tip.");
            case WITHDRAWAL_PAID -> text(
                "Retrait payé", "Votre retrait a été payé.",
                "Withdrawal paid", "Your withdrawal has been paid.");
            case WITHDRAWAL_REJECTED -> text(
                "Retrait refusé", "Ouvrez l'application pour voir la raison.",
                "Withdrawal declined", "Open the app to see the reason.");
            case DELIVERY_CANCELLED -> text(
                "Livraison annulée", "Une de vos livraisons a été annulée.",
                "Delivery cancelled", "One of your deliveries was cancelled.");
            case NEW_ORDER -> text(
                "Nouvelle commande", "Vous avez reçu une nouvelle commande.",
                "New order", "You received a new order.");
            case ORDER_CANCELLED_BY_CUSTOMER -> text(
                "Commande annulée", "Un client a annulé sa commande.",
                "Order cancelled", "A customer cancelled an order.");
            case NEW_BOOKING_REQUEST -> text(
                "Demande de table", "Un client demande une table.",
                "Table request", "A customer asked for a table.");
            case REVIEW_RECEIVED -> text(
                "Nouvel avis", "Un client a laissé un avis.",
                "New review", "A customer left a review.");
            case SUBSCRIPTION_LAPSED -> text(
                "Abonnement expiré", "Votre abonnement a expiré.",
                "Subscription expired", "Your subscription has expired.");
            case SUBSCRIPTION_PAYMENT_RECORDED -> text(
                "Paiement enregistré", "Le paiement de votre abonnement est enregistré.",
                "Payment recorded", "Your subscription payment was recorded.");
            case ORDER_ACCEPTED -> text(
                "Commande acceptée", "Le restaurant a accepté votre commande.",
                "Order accepted", "The restaurant accepted your order.");
            case ORDER_REJECTED -> text(
                "Commande refusée", "Le restaurant a refusé votre commande. Vous serez remboursé.",
                "Order declined", "The restaurant declined your order. You will be refunded.");
            case ORDER_PREPARING -> text(
                "En préparation", "Votre commande est en préparation.",
                "Being prepared", "Your order is being prepared.");
            case ORDER_READY -> text(
                "Commande prête", "Votre commande est prête, un livreur la récupère.",
                "Order ready", "Your order is ready for pickup by a rider.");
            case ORDER_DELIVERED -> text(
                "Commande livrée", "Bon appétit ! Votre commande a été livrée.",
                "Order delivered", "Enjoy your meal! Your order was delivered.");
            case ORDER_CANCELLED_BY_RESTAURANT -> text(
                "Commande annulée", "Le restaurant a annulé votre commande. Vous serez remboursé.",
                "Order cancelled", "The restaurant cancelled your order. You will be refunded.");
            case BOOKING_ACCEPTED -> text(
                "Réservation acceptée", "Le restaurant a accepté votre réservation.",
                "Booking accepted", "The restaurant accepted your booking.");
            case BOOKING_DECLINED -> text(
                "Réservation refusée", "Le restaurant a refusé votre réservation.",
                "Booking declined", "The restaurant declined your booking.");
            case BOOKING_UNANSWERED -> text(
                "Réservation sans réponse", "Le restaurant n'a pas répondu à temps. Choisissez une autre heure.",
                "No answer to your booking", "The restaurant did not answer in time. Please choose another time.");
            case BOOKING_TABLE_CHANGED -> text(
                "Votre table a changé", "Le restaurant vous a donné une autre table.",
                "Your table changed", "The restaurant gave you another table.");
            case TABLE_OPENED -> text(
                "Une table s'est libérée", "Réservez vite : elle n'est pas gardée pour vous.",
                "A table opened", "Book quickly: it is not kept for you.");
            case BOOKING_TOMORROW -> text(
                "Votre table demain", "Dites au restaurant si vous venez.",
                "Your table tomorrow", "Tell the restaurant whether you are coming.");
            case BOOKING_CANCELLED_BY_RESTAURANT -> text(
                "Réservation annulée", "Le restaurant a annulé votre réservation.",
                "Booking cancelled", "The restaurant cancelled your booking.");
            case REVIEW_REPLY -> text(
                "Réponse à votre avis", "Le restaurant a répondu à votre avis.",
                "Reply to your review", "The restaurant replied to your review.");
            case VISIT_REVIEW_ASKED -> text(
                "Comment s'est passé votre repas ?", "Donnez votre avis sur le restaurant.",
                "How was your meal?", "Share your review of the restaurant.");
            case ORDER_CANCELLED_NO_ANSWER -> text(
                "Commande annulée", "Le restaurant n'a pas répondu. Vous serez remboursé.",
                "Order cancelled", "The restaurant did not answer. You will be refunded.");
            case RIDER_CHANGED -> text(
                "Changement de livreur", "Nous cherchons un autre livreur pour votre commande.",
                "Rider change", "We are looking for another rider for your order.");
            case CUSTOMER_BLOCKED -> text(
                "Compte bloqué", "Contactez l'assistance pour en savoir plus.",
                "Account blocked", "Contact support to know more.");
            case CUSTOMER_UNBLOCKED -> text(
                "Compte débloqué", "Vous pouvez de nouveau commander.",
                "Account unblocked", "You can order again.");
            case DRIVER_SUSPENDED -> text(
                "Compte suspendu", "Contactez l'assistance pour en savoir plus.",
                "Account suspended", "Contact support to know more.");
            case DRIVER_REACTIVATED -> text(
                "Compte réactivé", "Vous pouvez de nouveau livrer.",
                "Account reactivated", "You can deliver again.");
            case DRIVER_DEACTIVATED -> text(
                "Compte désactivé", "Contactez l'assistance pour en savoir plus.",
                "Account deactivated", "Contact support to know more.");
            case SUPPORT_REQUEST_RESOLVED -> text(
                "Demande d'aide traitée", "Votre demande d'aide a été traitée.",
                "Help request answered", "Your help request was dealt with.");
            case DELIVERY_CODE_LOCKED -> text(
                "Code de livraison bloqué", "Une livraison est bloquée et demande votre attention.",
                "Delivery code locked", "A delivery is locked and needs your attention.");
            case RIDER_ASSIGNED -> text(
                "Livreur assigné", "Un livreur a pris en charge votre commande.",
                "Rider assigned", "A rider has taken your order.");
            case RIDER_AT_RESTAURANT -> text(
                "Livreur au restaurant", "Votre livreur est arrivé au restaurant.",
                "Rider at the restaurant", "Your rider has arrived at the restaurant.");
            case ORDER_PICKED_UP -> text(
                "Commande récupérée", "Votre livreur a récupéré votre commande et arrive.",
                "Order picked up", "Your rider has your order and is on the way.");
            case RIDER_ARRIVED -> text(
                "Votre commande est arrivée", "Votre livreur vous attend. Ouvrez l'application pour lui donner votre code de livraison.",
                "Your order has arrived", "Your rider is waiting for you. Open the app to give them your delivery code.");
            case ORDER_REFUNDED -> text(
                "Remboursement effectué", "Votre remboursement a été envoyé.",
                "Refund sent", "Your refund has been sent.");
            case DELIVERY_ASSIGNED_BY_ADMIN -> text(
                "Livraison assignée", "Naddina vous a assigné une livraison. Ouvrez l'application.",
                "Delivery assigned", "Naddina assigned you a delivery. Open the app.");
            case DELIVERY_CODE_UNLOCKED -> text(
                "Code de livraison débloqué", "Vous pouvez saisir de nouveau le code de livraison.",
                "Delivery code unlocked", "You can enter the delivery code again.");
            case REFERRAL_UNLOCKED -> text(
                "Invitez vos amis", "Votre première commande est livrée. Vous pouvez maintenant inviter des amis et gagner des réductions.",
                "Invite your friends", "Your first order is delivered. You can now invite friends and earn discounts.");
            case REFERRAL_JOINED -> text(
                "Un ami vous a rejoint", "Un ami a utilisé votre invitation. Votre récompense arrive après sa première commande.",
                "A friend joined", "A friend used your invitation. Your reward comes after their first order.");
            case REFERRAL_REWARDED -> text(
                "Réduction gagnée", "Vous avez gagné une réduction grâce à une invitation. Ouvrez l'application pour la voir.",
                "Discount earned", "You earned a discount through an invitation. Open the app to see it.");
            case PROMOTION_NEARBY -> text(
                "Promotion près de vous", "Un restaurant qui livre chez vous fait une promotion.",
                "Offer near you", "A restaurant that delivers to you has an offer.");
            case RESTAURANT_OPENED_NEARBY -> text(
                "Nouveau restaurant", "Un nouveau restaurant livre chez vous.",
                "New restaurant", "A new restaurant delivers to you.");
            case MISSED_CALL -> text(
                "Appel manqué", "Touchez pour rappeler.",
                "Missed call", "Tap to call back.");
            case CHAT_MESSAGE -> text(
                "Nouveau message", "Vous avez reçu un nouveau message.",
                "New message", "You have a new message.");
            case DRIVER_SET_OFFLINE -> text(
                "Vous êtes hors ligne", "Ouvrez l'app pour recevoir des commandes.",
                "You are offline", "Open the app to receive orders.");
            case DRIVER_APPLICATION_APPROVED -> text(
                "Candidature acceptée", "Bienvenue ! Connectez-vous pour commencer à livrer.",
                "Application approved", "Welcome! Sign in to start delivering.");
            case DRIVER_APPLICATION_REJECTED -> text(
                "Candidature refusée", "Ouvrez l'application pour voir la raison.",
                "Application declined", "Open the app to see the reason.");
            case DISPATCH_FAILED -> text(
                "Aucun livreur trouvé", "Une livraison n'a trouvé aucun livreur et demande votre attention.",
                "No rider found", "A delivery found no rider and needs your attention.");
            case OTP_DAILY_CEILING_REACHED -> text(
                "Plafond OTP atteint", "Le plafond quotidien d'envoi de codes OTP a été atteint.",
                "OTP ceiling reached", "The daily OTP send ceiling has been reached.");
            case ORDER_RIDER_ASSIGNED, ORDER_RIDER_AT_RESTAURANT, ORDER_HANDED_TO_RIDER,
                ORDER_REACHED_CUSTOMER, ORDER_RIDER_LEFT, ORDER_RIDER_NOT_FOUND,
                ORDER_UNANSWERED, BOOKING_CHANGED_BY_CUSTOMER, BOOKING_CANCELLED_BY_CUSTOMER,
                BOOKING_STILL_WAITING, BOOKING_CONFIRMED_BY_CUSTOMER, BOOKING_DAY_SUMMARY,
                BOOKING_IN_ONE_HOUR, BOOKING_ATTENDANCE_DUE, SUBSCRIPTION_DUE_SOON, SUBSCRIPTION_OVERDUE, BUSINESS_APPROVED,
                BUSINESS_REJECTED, BUSINESS_SUSPENDED, BUSINESS_REACTIVATED,
                BUSINESS_DEACTIVATED, OFFER_APPROVED,
                OFFER_REJECTED, OFFER_PAUSED -> RestaurantPushTexts.of(type);
            case NEW_TABLE_ORDER, TABLE_ORDER_CANCELLED_BY_CUSTOMER, TABLE_ORDER_UNANSWERED, TABLE_ORDER_ACCEPTED,
                TABLE_ORDER_SERVED, TABLE_ORDER_REFUSED, TABLE_ORDER_NO_ANSWER, TABLE_CASH_ASKED, TABLE_BILL_PAID,
                TABLE_JOIN_ASKED, TABLE_JOIN_ACCEPTED, TABLE_JOIN_REFUSED, TABLE_WAITER_CALLED, TABLE_WAITER_COMING ->
                 TablePushTexts.of(type);
            case PARTY_REQUESTED, PARTY_STILL_WAITING, PARTY_ACCEPTED, PARTY_CANCELLED, PARTY_PROPOSED, PARTY_DECLINED,
                PARTY_UNANSWERED -> PartyPushTexts.of(type);
            case LOYALTY_GIFT_WON, LOYALTY_GIFT_ENDS_SOON -> LoyaltyPushTexts.of(type);
        };
    }

    private static LocalizedPushText text(String frenchTitle, String frenchBody, String englishTitle, String englishBody) {
        return new LocalizedPushText(frenchTitle, frenchBody, englishTitle, englishBody);
    }
}
