package com.amansi.booking.application;

import com.amansi.booking.domain.ExtraOffer;
import com.amansi.booking.domain.ExtraOfferRepository;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.BookableLocation;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class ExtraOfferService {

    private final ExtraOfferRepository offers;
    private final BookingLocationQueryService locations;

    ExtraOfferService(ExtraOfferRepository offers, BookingLocationQueryService locations) {
        this.offers = offers;
        this.locations = locations;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public List<ExtraOffer> shownToCustomers(UUID locationId) {
        return offers.of(locationId);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_READ)
    public List<ExtraOffer> own(UUID locationId) {
        return offers.of(location(locationId).id());
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public List<ExtraOffer> replace(UUID locationId, List<ExtraOffer> wanted) {
        var location = location(locationId);
        var known = offers.of(locationId).stream().map(ExtraOffer::id).collect(Collectors.toSet());
        var kept = wanted.stream()
            .map(offer -> known.contains(offer.id())
                ? offer
                : new ExtraOffer(UUID.randomUUID(), offer.name(), offer.price(), offer.daysAhead()))
            .toList();
        offers.replace(location.businessId(), locationId, kept);
        return kept;
    }

    private BookableLocation location(UUID locationId) {
        return locations.findOwn(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
    }
}
