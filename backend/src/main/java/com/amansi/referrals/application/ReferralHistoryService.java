package com.amansi.referrals.application;

import com.amansi.referrals.domain.Referral;
import com.amansi.referrals.domain.ReferralCustomerDirectory;
import com.amansi.referrals.domain.ReferralReward;
import com.amansi.referrals.domain.ReferralRepository;
import com.amansi.referrals.domain.ReferralRewardRepository;
import com.amansi.referrals.domain.RewardCouponIssuer;
import com.amansi.referrals.domain.RewardPolicy;
import com.amansi.referrals.domain.RewardPolicyRepository;
import com.amansi.referrals.domain.RewardSide;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
public class ReferralHistoryService {

    private final ReferralRepository referrals;
    private final ReferralRewardRepository rewards;
    private final RewardCouponIssuer coupons;
    private final ReferralCustomerDirectory customers;
    private final RewardPolicyRepository policies;

    ReferralHistoryService(
            ReferralRepository referrals, ReferralRewardRepository rewards, RewardCouponIssuer coupons,
            ReferralCustomerDirectory customers, RewardPolicyRepository policies) {
        this.referrals = referrals;
        this.rewards = rewards;
        this.coupons = coupons;
        this.customers = customers;
        this.policies = policies;
    }

    @Transactional(readOnly = true)
    public Page<ReferralHistoryItem> historyOf(UUID inviterCustomerId, PageRequest pageRequest) {
        var page = referrals.pageOfInviter(inviterCustomerId, pageRequest);
        var names = customers.firstNamesOf(page.items().stream().map(Referral::referredCustomerId).toList());
        var rewardViews = rewardViewsOf(rewards.findOfReferrals(page.items().stream().map(Referral::id).toList()));
        return page.map(referral -> new ReferralHistoryItem(
            referral, names.get(referral.referredCustomerId()),
            rewardViews.stream().filter(view -> view.reward().referralId().equals(referral.id())
                && view.reward().side() == RewardSide.INVITER).findFirst().orElse(null)));
    }

    @Transactional(readOnly = true)
    public List<RewardView> rewardsOf(UUID customerId) {
        return rewardViewsOf(rewards.findOfBeneficiary(customerId));
    }

    @Transactional(readOnly = true)
    public Optional<ReferredByView> referredBy(UUID customerId) {
        return referrals.findByReferredCustomer(customerId).map(referral -> {
            var inviterName = customers.firstNamesOf(List.of(referral.inviterCustomerId())).get(referral.inviterCustomerId());
            var mine = rewardViewsOf(rewards.findOfReferrals(List.of(referral.id()))).stream()
                .filter(view -> view.reward().side() == RewardSide.INVITEE).findFirst().orElse(null);
            var preview = policies.latestOf(RewardSide.INVITEE).filter(RewardPolicy::enabled).orElse(null);
            return new ReferredByView(referral, inviterName, preview, mine);
        });
    }

    List<RewardView> rewardViewsOf(Collection<ReferralReward> found) {
        var couponViews = coupons.viewsOf(found.stream().map(ReferralReward::couponId).toList());
        return found.stream().map(reward -> new RewardView(reward, couponViews.get(reward.couponId()))).toList();
    }
}
