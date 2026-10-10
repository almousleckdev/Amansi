package com.amansi.referrals.application;

import com.amansi.referrals.domain.ReferralInvitationRepository;
import com.amansi.referrals.domain.ReferralRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.UUID;

@Service
public class ReferralMaintenanceService {

    private static final Logger LOG = LoggerFactory.getLogger(ReferralMaintenanceService.class);
    private static final int BATCH = 100;
    private static final int MAX_BATCHES = 50;

    private final ReferralInvitationRepository invitations;
    private final ReferralRepository referrals;
    private final ReferralInvitationService invitationService;
    private final ReferralQualificationService qualification;
    private final Clock clock;

    ReferralMaintenanceService(
            ReferralInvitationRepository invitations, ReferralRepository referrals, ReferralInvitationService invitationService,
            ReferralQualificationService qualification, Clock clock) {
        this.invitations = invitations;
        this.referrals = referrals;
        this.invitationService = invitationService;
        this.qualification = qualification;
        this.clock = clock;
    }

    public void run() {
        expireInvitations();
        reevaluateOpenReferrals();
    }

    void expireInvitations() {
        for (int batch = 0; batch < MAX_BATCHES; batch++) {
            var due = invitations.activeExpiredAt(clock.instant(), BATCH);
            if (due.isEmpty()) {
                return;
            }
            due.forEach(invitationService::expire);
        }
    }

    void reevaluateOpenReferrals() {
        UUID after = null;
        for (int batch = 0; batch < MAX_BATCHES; batch++) {
            var open = referrals.openAfter(after, BATCH);
            if (open.isEmpty()) {
                return;
            }
            for (var referral : open) {
                try {
                    qualification.reevaluate(referral.referredCustomerId());
                } catch (RuntimeException failure) {
                    LOG.warn("could not re-evaluate referral {}", referral.id(), failure);
                }
                after = referral.id();
            }
        }
    }
}
