package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.BookingSettingsService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Duration;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/locations/{locationId}/booking-settings")
public class BookingSettingsController {

    private final BookingSettingsService service;

    public BookingSettingsController(BookingSettingsService service) {
        this.service = service;
    }

    @GetMapping
    public BookingSettingsResponse get(@PathVariable UUID locationId) {
        return BookingSettingsResponse.from(service.get(locationId), service.today());
    }

    @PutMapping
    public BookingSettingsResponse change(
            @PathVariable UUID locationId, @Valid @RequestBody UpdateBookingSettingsRequest request) {
        var settings = service.change(
            locationId, request.acceptsBookings(), Duration.ofMinutes(request.visitMinutes()),
            Duration.ofHours(request.minNoticeHours()), request.largestParty(), request.closedDays());
        return BookingSettingsResponse.from(settings, service.today());
    }
}
