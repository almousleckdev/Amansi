package com.amansi.loyalty.application;

import com.amansi.loyalty.domain.CardOfCustomer;
import com.amansi.loyalty.domain.GuestLoyalty;
import com.amansi.loyalty.domain.LoyaltyGift;
import com.amansi.loyalty.domain.LoyaltyGiftRepository;
import com.amansi.platform.tenancy.TenantScoped;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Collection;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@NamedInterface
@Service
public class GuestLoyaltyQuery {

    private final LoyaltyGiftRepository gifts;
    private final Clock clock;

    GuestLoyaltyQuery(LoyaltyGiftRepository gifts, Clock clock) {
        this.gifts = gifts;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public Map<UUID, GuestLoyalty> of(Collection<UUID> customerIds) {
        var now = clock.instant();
        var ready = gifts.readyOf(customerIds, now).stream().map(LoyaltyGift::customerId).collect(Collectors.toSet());
        var cards = gifts.cardsOf(customerIds, now).stream()
            .collect(Collectors.toMap(held -> held.card().customerId(), CardOfCustomer::card));
        return Stream.concat(ready.stream(), cards.keySet().stream()).distinct()
            .collect(Collectors.toMap(Function.identity(), customerId -> {
                var card = cards.get(customerId);
                return new GuestLoyalty(
                    card == null ? 0 : card.visits(), card == null ? 0 : card.visitsNeeded(), ready.contains(customerId));
            }));
    }
}
