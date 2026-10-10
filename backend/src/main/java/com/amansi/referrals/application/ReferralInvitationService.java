package com.amansi.referrals.application;

import com.amansi.referrals.domain.EventActor;
import com.amansi.referrals.domain.ReferralEventType;
import com.amansi.referrals.domain.ReferralInvitation;
import com.amansi.referrals.domain.ReferralInvitationRepository;
import com.amansi.referrals.domain.ReferralOrderFacts;
import com.amansi.referrals.domain.ReferralRefusal;
import com.amansi.referrals.domain.ReferralRepository;
import com.amansi.referrals.domain.ReferralSettings;
import com.amansi.referrals.domain.ReferralTokenCodec;
import com.amansi.referrals.domain.RewardPolicy;
import com.amansi.referrals.domain.RewardPolicyRepository;
import com.amansi.referrals.domain.RewardSide;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;

@Service
public class ReferralInvitationService {

    private final ReferralInvitationRepository invitations;
    private final ReferralRepository referrals;
    private final RewardPolicyRepository policies;
    private final ReferralOrderFacts orders;
    private final ReferralTokenCodec tokens;
    private final ReferralSettings settings;
    private final ReferralAuditTrail audit;
    private final Clock clock;

    ReferralInvitationService(
            ReferralInvitationRepository invitations, ReferralRepository referrals, RewardPolicyRepository policies,
            ReferralOrderFacts orders, ReferralTokenCodec tokens, ReferralSettings settings, ReferralAuditTrail audit, Clock clock) {
        this.invitations = invitations;
        this.referrals = referrals;
        this.policies = policies;
        this.orders = orders;
        this.tokens = tokens;
        this.settings = settings;
        this.audit = audit;
        this.clock = clock;
    }

    @Transactional
    public InvitationOverview overview(UUID customerId) {
        var now = clock.instant();
        var unlocked = orders.hasReceivedAnOrder(customerId);
        var usable = usableInvitationOf(customerId, now);
        return new InvitationOverview(
            unlocked, usable == null ? null : viewOf(usable), usable == null && unlocked ? nextInvitationAt(customerId, now) : null,
            settings, enabledPolicy(RewardSide.INVITER), enabledPolicy(RewardSide.INVITEE));
    }

    @Transactional(noRollbackFor = ReferralRefusedException.class)
    public InvitationView create(UUID customerId) {
        invitations.lockInviter(customerId);
        var now = clock.instant();
        if (!orders.hasReceivedAnOrder(customerId)) {
            throw new ReferralRefusedException(ReferralRefusal.NOT_UNLOCKED);
        }
        var existing = usableInvitationOf(customerId, now);
        if (existing != null) {
            return viewOf(existing);
        }
        var next = nextInvitationAt(customerId, now);
        if (next != null) {
            throw new ReferralRefusedException(ReferralRefusal.COOLDOWN, Map.of("nextInvitationAt", next.toString()));
        }
        var invitation = ReferralInvitation.create(customerId, settings, now);
        invitations.insert(invitation);
        audit.record(invitation.id(), null, ReferralEventType.INVITATION_CREATED, EventActor.CUSTOMER, customerId, null);
        return viewOf(invitation);
    }

    @Transactional
    public void expire(UUID invitationId) {
        invitations.findByIdForUpdate(invitationId).ifPresent(invitation -> {
            if (invitation.hasExpiredAt(clock.instant()) && invitation.expire()) {
                invitations.update(invitation);
                audit.system(invitation.id(), null, ReferralEventType.INVITATION_EXPIRED, null);
            }
        });
    }

    private ReferralInvitation usableInvitationOf(UUID customerId, Instant now) {
        var active = invitations.findActiveOf(customerId);
        if (active.isEmpty()) {
            return null;
        }
        var invitation = active.get();
        if (invitation.hasExpiredAt(now)) {
            if (invitation.expire()) {
                invitations.update(invitation);
                audit.system(invitation.id(), null, ReferralEventType.INVITATION_EXPIRED, null);
            }
            return null;
        }
        return invitation;
    }

    private Instant nextInvitationAt(UUID customerId, Instant now) {
        return invitations.lastCreatedAt(customerId)
            .map(last -> last.plus(settings.invitationCooldown()))
            .filter(allowedAt -> allowedAt.isAfter(now))
            .orElse(null);
    }

    private InvitationView viewOf(ReferralInvitation invitation) {
        var token = tokens.tokenFor(invitation.id());
        return new InvitationView(invitation, token, settings.linkFor(token), referrals.countTakingASlot(invitation.id()));
    }

    private RewardPolicy enabledPolicy(RewardSide side) {
        return policies.latestOf(side).filter(RewardPolicy::enabled).orElse(null);
    }
}
