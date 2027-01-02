package com.amansi.booking.interfaces;

import com.amansi.booking.application.ExtraOfferService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/locations/{locationId}/booking-extras")
public class ExtraOfferController {

    private final ExtraOfferService offers;

    ExtraOfferController(ExtraOfferService offers) {
        this.offers = offers;
    }

    @GetMapping
    public List<ExtraOfferResponse> own(@PathVariable UUID locationId) {
        return ExtraOfferResponse.listOf(offers.own(locationId));
    }

    @PutMapping
    public List<ExtraOfferResponse> replace(
            @PathVariable UUID locationId, @Valid @RequestBody ExtraOffersRequest request) {
        return ExtraOfferResponse.listOf(offers.replace(locationId, request.toOffers()));
    }
}
