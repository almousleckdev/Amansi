package com.amansi.booking.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class BookingTermsService {

    private final BookingLocationQueryService locations;
    private final ExtraOfferService extras;

    BookingTermsService(BookingLocationQueryService locations, ExtraOfferService extras) {
        this.locations = locations;
        this.extras = extras;
    }

    public BookingTerms of(UUID locationId) {
        var location = locations.find(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        return new BookingTerms(location.largestParty(), extras.shownToCustomers(locationId));
    }
}
