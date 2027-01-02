package com.amansi.notifications.application;

import com.amansi.notifications.domain.NotificationType;

final class TablePushTexts {

    private TablePushTexts() {
    }

    static LocalizedPushText of(NotificationType type) {
        return switch (type) {
            case NEW_TABLE_ORDER -> new LocalizedPushText(
                "Commande à table", "Un client a commandé à sa table.",
                "Table order", "A customer ordered at their table.");
            case TABLE_ORDER_CANCELLED_BY_CUSTOMER -> new LocalizedPushText(
                "Commande à table annulée", "Un client a annulé sa commande à table.",
                "Table order cancelled", "A customer cancelled their table order.");
            case TABLE_ORDER_UNANSWERED -> new LocalizedPushText(
                "Commande à table sans réponse", "Une commande à table est restée sans réponse et a été annulée.",
                "Table order not answered", "A table order got no answer in time and was cancelled.");
            case TABLE_ORDER_ACCEPTED -> new LocalizedPushText(
                "Commande acceptée", "Le restaurant a accepté votre commande.",
                "Order accepted", "The restaurant accepted your order.");
            case TABLE_ORDER_SERVED -> new LocalizedPushText(
                "Bon appétit !", "Votre commande est servie.",
                "Enjoy your meal!", "Your order is served.");
            case TABLE_ORDER_REFUSED -> new LocalizedPushText(
                "Commande refusée", "Ouvrez l'application pour voir la raison.",
                "Order declined", "Open the app to see the reason.");
            case TABLE_ORDER_NO_ANSWER -> new LocalizedPushText(
                "Commande sans réponse", "Le restaurant n'a pas répondu. Appelez un serveur.",
                "No answer to your order", "The restaurant did not answer. Please call a waiter.");
            case TABLE_CASH_ASKED -> new LocalizedPushText(
                "Une table veut payer en espèces", "Ouvrez la table pour encaisser.",
                "A table wants to pay in cash", "Open the table to collect the cash.");
            case TABLE_BILL_PAID -> new LocalizedPushText(
                "Une table a payé", "L'addition est payée dans l'application.",
                "A table has paid", "The bill was paid in the app.");
            case TABLE_JOIN_ASKED -> new LocalizedPushText(
                "Quelqu'un veut rejoindre la table", "Ouvrez la table pour accepter ou refuser.",
                "Someone wants to join the table", "Open the table to accept or decline.");
            case TABLE_JOIN_ACCEPTED -> new LocalizedPushText(
                "Vous êtes à table", "Votre demande est acceptée. Vous pouvez commander.",
                "You are at the table", "Your request was accepted. You can order.");
            case TABLE_JOIN_REFUSED -> new LocalizedPushText(
                "Demande refusée", "Vous ne pouvez pas rejoindre cette table.",
                "Request declined", "You cannot join this table.");
            case TABLE_WAITER_CALLED -> new LocalizedPushText(
                "Une table appelle le serveur", "Ouvrez la salle pour répondre.",
                "A table is calling the waiter", "Open the room to answer.");
            case TABLE_WAITER_COMING -> new LocalizedPushText(
                "Le serveur arrive", "Le restaurant a vu votre appel.",
                "The waiter is coming", "The restaurant has seen your call.");
            default -> throw new IllegalArgumentException("not a table notification: " + type);
        };
    }
}
