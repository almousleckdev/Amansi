package com.amansi.promotions.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.promotions.domain.FinishedOfferRepository;
import com.amansi.promotions.domain.OfferKind;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@Service
public class VendorOfferRemovalService {

    private final FinishedOfferRepository offers;
    private final Clock clock;

    public VendorOfferRemovalService(FinishedOfferRepository offers, Clock clock) {
        this.offers = offers;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public void remove(OfferKind kind, UUID id) {
        if (!offers.exists(kind, id)) {
            throw new ResourceNotFoundException("offer not found");
        }
        if (!offers.removeFromList(kind, id, clock.instant())) {
            throw new ConflictException("only an offer that ended can be removed", "OFFER_STATE_INVALID", Map.of());
        }
    }
}
