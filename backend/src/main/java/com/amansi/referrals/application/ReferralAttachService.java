package com.amansi.referrals.application;

import com.amansi.platform.api.RateLimitedException;
import com.amansi.referrals.domain.EventActor;
import com.amansi.referrals.domain.InvitationStatus;
import com.amansi.referrals.domain.Referral;
import com.amansi.referrals.domain.ReferralCustomer;
import com.amansi.referrals.domain.ReferralCustomerDirectory;
import com.amansi.referrals.domain.ReferralEventType;
import com.amansi.referrals.domain.ReferralInvitation;
import com.amansi.referrals.domain.ReferralInvitationRepository;
import com.amansi.referrals.domain.ReferralOrderFacts;
import com.amansi.referrals.domain.ReferralRefusal;
import com.amansi.referrals.domain.ReferralRepository;
import com.amansi.referrals.domain.ReferralTokenCodec;
import com.amansi.referrals.domain.RewardPolicy;
import com.amansi.referrals.domain.RewardPolicyRepository;
import com.amansi.referrals.domain.RewardSide;
import com.amansi.sharedkernel.RateLimiter;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

@Service
public class ReferralAttachService {

    static final int ATTEMPTS_PER_HOUR = 10;

    private final ReferralTokenCodec tokens;
    private final ReferralInvitationRepository invitations;
    private final ReferralRepository referrals;
    private final RewardPolicyRepository policies;
    private final ReferralCustomerDirectory customers;
    private final ReferralOrderFacts orders;
    private final ReferralAuditTrail audit;
    private final ApplicationEventPublisher events;
    private final RateLimiter rateLimiter;
    private final Clock clock;

    ReferralAttachService(
            ReferralTokenCodec tokens, ReferralInvitationRepository invitations, ReferralRepository referrals,
            RewardPolicyRepository policies, ReferralCustomerDirectory customers, ReferralOrderFacts orders,
            ReferralAuditTrail audit, ApplicationEventPublisher events, RateLimiter rateLimiter, Clock clock) {
        this.tokens = tokens;
        this.invitations = invitations;
        this.referrals = referrals;
        this.policies = policies;
        this.customers = customers;
        this.orders = orders;
        this.audit = audit;
        this.events = events;
        this.rateLimiter = rateLimiter;
        this.clock = clock;
    }

    @Transactional(noRollbackFor = ReferralRefusedException.class)
    public AttachResult attach(UUID referredCustomerId, String token) {
        if (!rateLimiter.allowRequest("referral:attach:" + referredCustomerId, ATTEMPTS_PER_HOUR, Duration.ofHours(1))) {
            throw new RateLimitedException("too many invitation attempts, please try again later");
        }
        var now = clock.instant();
        var invitationId = tokens.invitationIdOf(token).orElseThrow(() -> new ReferralRefusedException(ReferralRefusal.INVALID_CODE));
        var invitation = invitations.findByIdForUpdate(invitationId)
            .orElseThrow(() -> new ReferralRefusedException(ReferralRefusal.INVALID_CODE));
        requireUsable(invitation, now);
        if (invitation.inviterCustomerId().equals(referredCustomerId)) {
            throw new ReferralRefusedException(ReferralRefusal.OWN_INVITATION);
        }
        if (referrals.existsForReferredCustomer(referredCustomerId)) {
            throw new ReferralRefusedException(ReferralRefusal.ALREADY_REFERRED);
        }
        var referred = customers.find(referredCustomerId)
            .filter(ReferralCustomer::active)
            .orElseThrow(() -> new ReferralRefusedException(ReferralRefusal.INVITER_UNAVAILABLE));
        var inviter = customers.find(invitation.inviterCustomerId())
            .filter(ReferralCustomer::active)
            .orElseThrow(() -> new ReferralRefusedException(ReferralRefusal.INVITER_UNAVAILABLE));
        if (sharesPhone(referred, inviter)) {
            throw new ReferralRefusedException(ReferralRefusal.OWN_INVITATION);
        }
        if (orders.hasOrdered(referredCustomerId)) {
            throw new ReferralRefusedException(ReferralRefusal.NOT_NEW_CUSTOMER);
        }
        var taken = referrals.countTakingASlot(invitation.id());
        if (taken >= invitation.maxReferrals()) {
            exhaust(invitation);
            throw new ReferralRefusedException(ReferralRefusal.FULL);
        }
        var referral = Referral.attach(invitation, referredCustomerId, now);
        if (!referrals.insert(referral)) {
            throw new ReferralRefusedException(ReferralRefusal.ALREADY_REFERRED);
        }
        audit.record(invitation.id(), referral.id(), ReferralEventType.ATTACHED, EventActor.CUSTOMER, referredCustomerId, null);
        if (taken + 1 >= invitation.maxReferrals()) {
            exhaust(invitation);
        }
        events.publishEvent(new ReferralJoined(referral.id(), invitation.inviterCustomerId(), referred.firstName()));
        return new AttachResult(referral, inviter.firstName(), policies.latestOf(RewardSide.INVITEE).filter(RewardPolicy::enabled).orElse(null));
    }

    private void requireUsable(ReferralInvitation invitation, java.time.Instant now) {
        if (invitation.status() == InvitationStatus.REVOKED) {
            throw new ReferralRefusedException(ReferralRefusal.REVOKED);
        }
        if (invitation.status() == InvitationStatus.EXHAUSTED) {
            throw new ReferralRefusedException(ReferralRefusal.FULL);
        }
        if (invitation.hasExpiredAt(now) || invitation.status() == InvitationStatus.EXPIRED) {
            if (invitation.expire()) {
                invitations.update(invitation);
                audit.system(invitation.id(), null, ReferralEventType.INVITATION_EXPIRED, null);
            }
            throw new ReferralRefusedException(ReferralRefusal.EXPIRED);
        }
    }

    private void exhaust(ReferralInvitation invitation) {
        if (invitation.status() == InvitationStatus.ACTIVE) {
            invitation.exhaust();
            invitations.update(invitation);
            audit.system(invitation.id(), null, ReferralEventType.INVITATION_EXHAUSTED, null);
        }
    }

    private static boolean sharesPhone(ReferralCustomer referred, ReferralCustomer inviter) {
        return referred.phoneNumber() != null && referred.phoneNumber().equals(inviter.phoneNumber());
    }
}
