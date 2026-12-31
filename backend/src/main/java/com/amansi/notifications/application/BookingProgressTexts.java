package com.amansi.notifications.application;

import com.amansi.booking.application.BookingProgressView;
import com.amansi.notifications.domain.BookingProgressStage;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.format.DateTimeFormatter;

@Component
class BookingProgressTexts {

    private static final DateTimeFormatter HOUR =
        DateTimeFormatter.ofPattern("HH:mm").withZone(BookingLocationQueryService.operatingZone());

    String titleOf(BookingProgressStage stage, BookingProgressView booking, String language) {
        var english = isEnglish(language);
        return switch (stage) {
            case TABLE_SOON -> (english ? "Your table at " : "Votre table chez ") + booking.businessName();
            case TIME_TO_LEAVE -> english ? "Time to leave" : "C'est l'heure de partir";
            case TABLE_READY -> english ? "Your table is ready" : "Votre table est prête";
            case CLOSED -> english ? "Booking over" : "Réservation terminée";
        };
    }

    @Nullable String detailOf(BookingProgressStage stage, BookingProgressView booking, String language) {
        var time = HOUR.format(booking.startsAt()) + " · " + guests(booking.partySize(), isEnglish(language));
        return switch (stage) {
            case TABLE_SOON -> time;
            case TIME_TO_LEAVE, TABLE_READY -> booking.businessName() + " · " + time;
            case CLOSED -> null;
        };
    }

    private static String guests(int count, boolean english) {
        var word = english ? (count == 1 ? "guest" : "guests") : (count == 1 ? "personne" : "personnes");
        return count + " " + word;
    }

    private static boolean isEnglish(String language) {
        return language.startsWith("en");
    }
}
