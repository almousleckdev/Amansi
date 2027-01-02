package com.amansi.notifications.application;

import com.amansi.notifications.domain.NotificationType;

final class PartyPushTexts {

    private PartyPushTexts() {
    }

    static LocalizedPushText of(NotificationType type) {
        return switch (type) {
            case PARTY_REQUESTED -> new LocalizedPushText(
                "Demande de fête", "Un client veut fêter chez vous. Faites-lui une proposition.",
                "Party request", "A customer wants to hold a party. Send them a proposal.");
            case PARTY_STILL_WAITING -> new LocalizedPushText(
                "Demande de fête en attente", "Un client attend toujours votre proposition.",
                "Party request waiting", "A customer is still waiting for your proposal.");
            case PARTY_ACCEPTED -> new LocalizedPushText(
                "Proposition acceptée", "Le client a accepté. La fête est dans vos réservations.",
                "Proposal accepted", "The customer accepted. The party is in your bookings.");
            case PARTY_CANCELLED -> new LocalizedPushText(
                "Demande de fête annulée", "Le client ne veut plus de cette fête.",
                "Party request cancelled", "The customer no longer wants this party.");
            case PARTY_PROPOSED -> new LocalizedPushText(
                "Le restaurant vous répond", "Votre proposition est prête. Acceptez-la pour garder la date.",
                "The restaurant answered", "Your proposal is ready. Accept it to keep the date.");
            case PARTY_DECLINED -> new LocalizedPushText(
                "Demande de fête refusée", "Le restaurant ne peut pas vous recevoir ce jour-là.",
                "Party request declined", "The restaurant cannot host you that day.");
            case PARTY_UNANSWERED -> new LocalizedPushText(
                "Demande de fête sans réponse", "Le restaurant n'a pas répondu à temps. Essayez-en un autre.",
                "No answer to your party request", "The restaurant did not answer in time. Try another one.");
            default -> throw new IllegalArgumentException("not a party notification: " + type);
        };
    }
}
