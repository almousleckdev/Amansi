package com.amansi.referrals.application;

import com.amansi.referrals.domain.EventActor;
import com.amansi.referrals.domain.ReferralEvent;
import com.amansi.referrals.domain.ReferralEventRepository;
import com.amansi.referrals.domain.ReferralEventType;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.UUID;

@Component
class ReferralAuditTrail {

    private final ReferralEventRepository events;
    private final Clock clock;

    ReferralAuditTrail(ReferralEventRepository events, Clock clock) {
        this.events = events;
        this.clock = clock;
    }

    void record(
            @Nullable UUID invitationId, @Nullable UUID referralId, ReferralEventType type, EventActor actor,
            @Nullable UUID actorId, @Nullable String detail) {
        events.record(ReferralEvent.of(invitationId, referralId, type, actor, actorId, detail, clock.instant()));
    }

    void system(@Nullable UUID invitationId, @Nullable UUID referralId, ReferralEventType type, @Nullable String detail) {
        record(invitationId, referralId, type, EventActor.SYSTEM, null, detail);
    }
}
