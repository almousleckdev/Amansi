package com.amansi.booking.interfaces;

import com.amansi.booking.application.BookingTermsService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
public class BookingTermsController {

    private final BookingTermsService terms;

    BookingTermsController(BookingTermsService terms) {
        this.terms = terms;
    }

    @GetMapping("/api/v1/customer/storefront/locations/{locationId}/booking-terms")
    public BookingTermsResponse of(@PathVariable UUID locationId) {
        return BookingTermsResponse.from(terms.of(locationId));
    }
}
