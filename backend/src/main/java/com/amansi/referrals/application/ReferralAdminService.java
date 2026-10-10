package com.amansi.referrals.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.referrals.domain.EventActor;
import com.amansi.referrals.domain.Referral;
import com.amansi.referrals.domain.ReferralCustomerDirectory;
import com.amansi.referrals.domain.ReferralEvent;
import com.amansi.referrals.domain.ReferralEventRepository;
import com.amansi.referrals.domain.ReferralEventType;
import com.amansi.referrals.domain.ReferralInvitationRepository;
import com.amansi.referrals.domain.ReferralRepository;
import com.amansi.referrals.domain.ReferralRewardRepository;
import com.amansi.referrals.domain.ReferralStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
public class ReferralAdminService {

    private static final String REFERRAL_RESOURCE = "Referral";
    private static final String INVITATION_RESOURCE = "ReferralInvitation";

    private final ReferralRepository referrals;
    private final ReferralInvitationRepository invitations;
    private final ReferralRewardRepository rewards;
    private final ReferralEventRepository events;
    private final ReferralCustomerDirectory customers;
    private final ReferralHistoryService history;
    private final ReferralAuditTrail audit;
    private final AdminActionAuditor auditor;
    private final Clock clock;

    ReferralAdminService(
            ReferralRepository referrals, ReferralInvitationRepository invitations, ReferralRewardRepository rewards,
            ReferralEventRepository events, ReferralCustomerDirectory customers, ReferralHistoryService history,
            ReferralAuditTrail audit, AdminActionAuditor auditor, Clock clock) {
        this.referrals = referrals;
        this.invitations = invitations;
        this.rewards = rewards;
        this.events = events;
        this.customers = customers;
        this.history = history;
        this.audit = audit;
        this.auditor = auditor;
        this.clock = clock;
    }

    @RequiresPermission(Permission.REFERRAL_READ)
    @Transactional(readOnly = true)
    public Page<AdminReferralView> search(@Nullable ReferralStatus status, @Nullable UUID inviterCustomerId, PageRequest pageRequest) {
        var page = referrals.search(status, inviterCustomerId, pageRequest);
        var ids = new ArrayList<UUID>();
        page.items().forEach(referral -> {
            ids.add(referral.inviterCustomerId());
            ids.add(referral.referredCustomerId());
        });
        var names = customers.firstNamesOf(ids);
        var rewardViews = history.rewardViewsOf(rewards.findOfReferrals(page.items().stream().map(Referral::id).toList()));
        return page.map(referral -> new AdminReferralView(
            referral, names.get(referral.inviterCustomerId()), names.get(referral.referredCustomerId()),
            rewardViews.stream().filter(view -> view.reward().referralId().equals(referral.id())).toList()));
    }

    @RequiresPermission(Permission.REFERRAL_READ)
    @Transactional(readOnly = true)
    public List<ReferralEvent> eventsOf(UUID referralId) {
        if (referrals.findById(referralId).isEmpty()) {
            throw new ResourceNotFoundException("referral not found");
        }
        return events.ofReferral(referralId);
    }

    @RequiresPermission(Permission.REFERRAL_MANAGE)
    @Transactional
    public void reject(UUID referralId, String reason) {
        var referral = referrals.findByIdForUpdate(referralId).orElseThrow(() -> new ResourceNotFoundException("referral not found"));
        referral.reject(reason.trim(), clock.instant());
        referrals.update(referral);
        var adminId = adminId();
        audit.record(referral.invitationId(), referral.id(), ReferralEventType.REJECTED, EventActor.ADMIN, adminId, reason.trim());
        auditor.record("REFERRAL_REJECTED", REFERRAL_RESOURCE, referralId.toString(), reason.trim());
    }

    @RequiresPermission(Permission.REFERRAL_MANAGE)
    @Transactional
    public void revokeInvitation(UUID invitationId, String reason) {
        var invitation = invitations.findByIdForUpdate(invitationId)
            .orElseThrow(() -> new ResourceNotFoundException("invitation not found"));
        invitation.revoke(adminId(), reason.trim(), clock.instant());
        invitations.update(invitation);
        audit.record(invitation.id(), null, ReferralEventType.INVITATION_REVOKED, EventActor.ADMIN, adminId(), reason.trim());
        auditor.record("REFERRAL_INVITATION_REVOKED", INVITATION_RESOURCE, invitationId.toString(), reason.trim());
    }

    private UUID adminId() {
        return auditor.currentAdminId().orElseThrow(() -> new ConflictException("an administrator is required"));
    }
}
