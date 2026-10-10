package com.amansi.referrals.application;

import com.amansi.referrals.domain.ReferralInvitation;

public record InvitationView(ReferralInvitation invitation, String token, String link, long usedSlots) {

    public long remainingSlots() {
        return Math.max(0, invitation.maxReferrals() - usedSlots);
    }
}
