package com.amansi.promotions.application;

import com.amansi.promotions.domain.Feast;
import com.amansi.promotions.domain.FeastRepository;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class FeastCalendarService {

    private final FeastRepository feasts;
    private final Clock clock;

    public FeastCalendarService(FeastRepository feasts, Clock clock) {
        this.feasts = feasts;
        this.clock = clock;
    }

    @RequiresVendorPermission(VendorPermission.PROMOTION_READ)
    public List<Feast> notOver() {
        var today = LocalDate.ofInstant(clock.instant(), BookingLocationQueryService.operatingZone());
        return feasts.findAll().stream().filter(feast -> !feast.isOverOn(today)).toList();
    }

    void requireKnown(@Nullable UUID feastId) {
        if (feastId != null && feasts.findById(feastId).isEmpty()) {
            throw new ResourceNotFoundException("feast not found");
        }
    }
}
