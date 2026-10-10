package com.amansi.referrals.application;

import com.amansi.referrals.domain.Referral;
import com.amansi.referrals.domain.ReferralEventType;
import com.amansi.referrals.domain.ReferralReward;
import com.amansi.referrals.domain.ReferralRewardRepository;
import com.amansi.referrals.domain.RewardCouponIssuer;
import com.amansi.referrals.domain.RewardPolicy;
import com.amansi.referrals.domain.RewardPolicyRepository;
import com.amansi.referrals.domain.RewardSide;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.UUID;

@Component
class ReferralRewardService {

    private final RewardPolicyRepository policies;
    private final ReferralRewardRepository rewards;
    private final RewardCouponIssuer issuer;
    private final ReferralAuditTrail audit;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    ReferralRewardService(
            RewardPolicyRepository policies, ReferralRewardRepository rewards, RewardCouponIssuer issuer, ReferralAuditTrail audit,
            ApplicationEventPublisher events, Clock clock) {
        this.policies = policies;
        this.rewards = rewards;
        this.issuer = issuer;
        this.audit = audit;
        this.events = events;
        this.clock = clock;
    }

    boolean issueFor(Referral referral) {
        var inviterPolicy = policies.latestOf(RewardSide.INVITER);
        if (inviterPolicy.isEmpty() || policies.latestOf(RewardSide.INVITEE).isEmpty()) {
            return false;
        }
        if (!inviterPolicy.get().enabled() && rewards.findOf(referral.id(), RewardSide.INVITER).isEmpty()) {
            return false;
        }
        issueSide(referral, RewardSide.INVITER, referral.inviterCustomerId());
        issueSide(referral, RewardSide.INVITEE, referral.referredCustomerId());
        return rewards.findOf(referral.id(), RewardSide.INVITER).isPresent();
    }

    private void issueSide(Referral referral, RewardSide side, UUID beneficiary) {
        if (rewards.findOf(referral.id(), side).isPresent()) {
            return;
        }
        var policy = policies.latestOf(side).filter(RewardPolicy::enabled);
        if (policy.isEmpty()) {
            return;
        }
        var issued = issuer.issue(beneficiary, referral.id(), side, policy.get().terms());
        var reward = new ReferralReward(UUID.randomUUID(), referral.id(), side, beneficiary, issued.couponId(), policy.get().id(), clock.instant());
        if (rewards.insert(reward)) {
            audit.system(null, referral.id(), ReferralEventType.REWARD_ISSUED, side.name() + " policy v" + policy.get().version());
            events.publishEvent(new ReferralRewarded(referral.id(), beneficiary, side, issued.code()));
        }
    }
}
