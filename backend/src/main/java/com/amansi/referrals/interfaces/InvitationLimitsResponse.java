package com.amansi.referrals.interfaces;

public record InvitationLimitsResponse(int maxReferrals, long validityDays, long cooldownDays) {
}
