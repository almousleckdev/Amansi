package com.amansi.notifications.interfaces;

import com.amansi.booking.application.BookingProgressQuery;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.notifications.application.ProgressCardService;
import com.amansi.notifications.domain.ProgressSubject;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/booking-progress")
public class CustomerBookingProgressController {

    private final ProgressCardService cards;
    private final BookingProgressQuery bookings;

    CustomerBookingProgressController(ProgressCardService cards, BookingProgressQuery bookings) {
        this.cards = cards;
        this.bookings = bookings;
    }

    @GetMapping
    public List<UUID> current() {
        return bookings.currentOf(currentCustomerId());
    }

    @GetMapping("/{bookingId}")
    public ProgressCardResponse progress(
            @PathVariable UUID bookingId, @RequestParam(defaultValue = "fr") String language) {
        return ProgressCardResponse.from(
            cards.cardOf(currentCustomerId(), ProgressSubject.BOOKING, bookingId, language));
    }

    @PutMapping("/{bookingId}/iphone")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void registerActivity(@PathVariable UUID bookingId, @Valid @RequestBody AppleActivityTokenRequest request) {
        cards.registerActivity(currentCustomerId(), ProgressSubject.BOOKING, bookingId, request.toToken());
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
