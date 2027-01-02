package com.amansi.loyalty.application;

import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.loyalty.domain.LoyaltyGiftRepository;
import com.amansi.loyalty.domain.LoyaltySystemRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class LoyaltyGiftService {

    private final LoyaltyGiftRepository gifts;
    private final LoyaltySystemRepository system;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    LoyaltyGiftService(
            LoyaltyGiftRepository gifts, LoyaltySystemRepository system, ApplicationEventPublisher events, Clock clock) {
        this.gifts = gifts;
        this.system = system;
        this.events = events;
        this.clock = clock;
    }

    public Optional<ReadyGift> readyFor(UUID customerId, UUID businessId) {
        return system.firstReadyOf(customerId, businessId, clock.instant()).map(ReadyGift::of);
    }

    @Transactional
    @CustomerScoped
    public void useInOrder(UUID giftId, UUID orderId) {
        if (!gifts.useInOrder(giftId, orderId, clock.instant())) {
            throw noLongerAvailable();
        }
    }

    @Transactional
    public void freeFromOrder(UUID orderId) {
        events.publishEvent(new OrderGiftFreed(orderId));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public List<ReadyGift> readyAmong(Collection<UUID> customerIds) {
        return gifts.readyOf(customerIds, clock.instant()).stream().map(ReadyGift::of).toList();
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public void giveAtTable(ReadyGift gift, UUID visitId, UUID staffAccountId) {
        if (!gifts.giveAtTable(gift.id(), gift.customerId(), visitId, staffAccountId, clock.instant())) {
            throw noLongerAvailable();
        }
    }

    private static ConflictException noLongerAvailable() {
        return new ConflictException("this gift is no longer available", "GIFT_NO_LONGER_AVAILABLE", Map.of());
    }
}
