package com.amansi.loyalty.application;

import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.loyalty.domain.LoyaltyGiftRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class CustomerLoyaltyService {

    private final LoyaltyGiftRepository gifts;
    private final Clock clock;

    CustomerLoyaltyService(LoyaltyGiftRepository gifts, Clock clock) {
        this.gifts = gifts;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public CustomerLoyalty of(UUID customerId) {
        var now = clock.instant();
        var own = List.of(customerId);
        return new CustomerLoyalty(gifts.cardsOf(own, now), gifts.readyOf(own, now));
    }
}
