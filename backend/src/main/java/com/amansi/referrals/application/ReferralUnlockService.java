package com.amansi.referrals.application;

import com.amansi.referrals.domain.ReferralUnlockRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class ReferralUnlockService {

    private final ReferralUnlockRepository unlocks;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    ReferralUnlockService(ReferralUnlockRepository unlocks, ApplicationEventPublisher events, Clock clock) {
        this.unlocks = unlocks;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    public void customerReceivedAnOrder(UUID customerId) {
        if (unlocks.unlock(customerId, clock.instant())) {
            events.publishEvent(new ReferralUnlocked(customerId));
        }
    }
}
