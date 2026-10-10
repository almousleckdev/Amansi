package com.amansi.referrals.application;

import com.amansi.referrals.domain.Referral;
import com.amansi.referrals.domain.ReferralEventType;
import com.amansi.referrals.domain.ReferralOrderFacts;
import com.amansi.referrals.domain.ReferralRepository;
import com.amansi.referrals.domain.ReferralSettings;
import com.amansi.referrals.domain.ReferralStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class ReferralQualificationService {

    private final ReferralRepository referrals;
    private final ReferralOrderFacts orders;
    private final ReferralRewardService rewards;
    private final ReferralSettings settings;
    private final ReferralAuditTrail audit;
    private final Clock clock;

    ReferralQualificationService(
            ReferralRepository referrals, ReferralOrderFacts orders, ReferralRewardService rewards, ReferralSettings settings,
            ReferralAuditTrail audit, Clock clock) {
        this.referrals = referrals;
        this.orders = orders;
        this.rewards = rewards;
        this.settings = settings;
        this.audit = audit;
        this.clock = clock;
    }

    @Transactional
    public void reevaluate(UUID referredCustomerId) {
        var found = referrals.findByReferredCustomerForUpdate(referredCustomerId);
        if (found.isEmpty() || !found.get().status().isOpen()) {
            return;
        }
        var referral = found.get();
        var now = clock.instant();
        if (referral.status() == ReferralStatus.QUALIFIED) {
            reward(referral);
            return;
        }
        if (referral.qualificationWindowEndedAt(now, settings)) {
            referral.expire(now);
            referrals.update(referral);
            audit.system(referral.invitationId(), referral.id(), ReferralEventType.EXPIRED, "qualification window ended");
            return;
        }
        var qualifying = orders.firstQualifyingOrder(referredCustomerId, settings.minimumQualifyingOrderMinorUnits());
        if (qualifying.isPresent()) {
            referral.qualify(qualifying.get().orderId(), now);
            referrals.update(referral);
            audit.system(referral.invitationId(), referral.id(), ReferralEventType.QUALIFIED, "order " + qualifying.get().orderId());
            reward(referral);
            return;
        }
        trackOrderInProgress(referral);
    }

    private void trackOrderInProgress(Referral referral) {
        var now = clock.instant();
        if (orders.hasPaidOrderInProgress(referral.referredCustomerId())) {
            if (referral.markOrderInProgress(now)) {
                referrals.update(referral);
                audit.system(referral.invitationId(), referral.id(), ReferralEventType.ORDER_REGISTERED, null);
            }
        } else if (referral.markNoOrderInProgress(now)) {
            referrals.update(referral);
            audit.system(referral.invitationId(), referral.id(), ReferralEventType.ORDER_WITHDRAWN, null);
        }
    }

    private void reward(Referral referral) {
        if (rewards.issueFor(referral)) {
            referral.reward(clock.instant());
            referrals.update(referral);
            audit.system(referral.invitationId(), referral.id(), ReferralEventType.REWARDED, null);
        }
    }
}
