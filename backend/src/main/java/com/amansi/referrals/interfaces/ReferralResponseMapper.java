package com.amansi.referrals.interfaces;

import com.amansi.referrals.application.AdminReferralView;
import com.amansi.referrals.application.AttachResult;
import com.amansi.referrals.application.InvitationOverview;
import com.amansi.referrals.application.InvitationView;
import com.amansi.referrals.application.ReferralHistoryItem;
import com.amansi.referrals.application.ReferredByView;
import com.amansi.referrals.application.RewardView;
import com.amansi.referrals.domain.ReferralEvent;
import com.amansi.referrals.domain.RewardPolicy;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

@Component
class ReferralResponseMapper {

    InvitationOverviewResponse overview(InvitationOverview overview) {
        var settings = overview.settings();
        return new InvitationOverviewResponse(
            overview.unlocked(), overview.invitation() == null ? null : invitation(overview.invitation()),
            overview.nextInvitationAt(),
            new InvitationLimitsResponse(
                settings.maxReferralsPerInvitation(), settings.invitationValidity().toDays(), settings.invitationCooldown().toDays()),
            preview(overview.inviterReward()), preview(overview.inviteeReward()));
    }

    InvitationResponse invitation(InvitationView view) {
        var invitation = view.invitation();
        return new InvitationResponse(
            invitation.id(), view.token(), view.link(), invitation.status().name(), invitation.createdAt(), invitation.expiresAt(),
            invitation.maxReferrals(), view.usedSlots(), view.remainingSlots());
    }

    AttachResponse attach(AttachResult result) {
        return new AttachResponse(
            result.referral().id(), result.referral().status().name(), result.inviterFirstName(), preview(result.inviteeReward()));
    }

    ReferralItemResponse item(ReferralHistoryItem item) {
        var referral = item.referral();
        return new ReferralItemResponse(
            referral.id(), item.friendFirstName(), referral.status().name(), referral.attachedAt(), referral.qualifiedAt(),
            referral.rewardedAt(), item.inviterReward() == null ? null : reward(item.inviterReward()));
    }

    ReferredByResponse referredBy(ReferredByView view) {
        var referral = view.referral();
        return new ReferredByResponse(
            referral.id(), referral.status().name(), view.inviterFirstName(), referral.attachedAt(), preview(view.inviteeReward()),
            view.myReward() == null ? null : reward(view.myReward()));
    }

    RewardResponse reward(RewardView view) {
        var reward = view.reward();
        var coupon = view.coupon();
        return new RewardResponse(
            reward.id(), reward.referralId(), reward.side().name(), coupon == null ? null : coupon.code(),
            coupon == null ? null : coupon.state().name(), coupon == null ? null : coupon.kind().name(),
            coupon == null ? 0 : coupon.value(), coupon == null ? null : coupon.maxDiscountMinorUnits(),
            coupon == null ? null : coupon.minimumOrderMinorUnits(), coupon == null ? null : coupon.validUntil(), reward.issuedAt());
    }

    AdminReferralResponse admin(AdminReferralView view) {
        var referral = view.referral();
        return new AdminReferralResponse(
            referral.id(), referral.invitationId(), referral.inviterCustomerId(), view.inviterName(), referral.referredCustomerId(),
            view.referredName(), referral.status().name(), referral.attachedAt(), referral.registeredAt(), referral.qualifyingOrderId(),
            referral.qualifiedAt(), referral.rewardedAt(), referral.rejectionReason(), view.rewards().stream().map(this::reward).toList());
    }

    ReferralEventResponse event(ReferralEvent event) {
        return new ReferralEventResponse(event.type().name(), event.actorType().name(), event.actorId(), event.detail(), event.createdAt());
    }

    RewardPolicyResponse policy(RewardPolicy policy) {
        var terms = policy.terms();
        return new RewardPolicyResponse(
            policy.id(), policy.side().name(), policy.version(), terms.enabled(), terms.kind().name(), terms.value(),
            terms.maxDiscountMinorUnits(), terms.minimumOrderMinorUnits(), terms.validDays(), policy.createdBy(), policy.createdAt());
    }

    @Nullable RewardPreviewResponse preview(@Nullable RewardPolicy policy) {
        if (policy == null) {
            return null;
        }
        var terms = policy.terms();
        return new RewardPreviewResponse(
            terms.kind().name(), terms.value(), terms.maxDiscountMinorUnits(), terms.minimumOrderMinorUnits(), terms.validDays());
    }
}
