package com.amansi.referrals.domain;

import java.time.Duration;

public record ReferralSettings(
    Duration invitationValidity,
    int maxReferralsPerInvitation,
    Duration invitationCooldown,
    Duration qualificationWindow,
    long minimumQualifyingOrderMinorUnits,
    String linkBaseUrl) {

    public ReferralSettings {
        if (invitationValidity.isZero() || invitationValidity.isNegative()) {
            throw new IllegalArgumentException("an invitation must be valid for some time");
        }
        if (maxReferralsPerInvitation < 1) {
            throw new IllegalArgumentException("an invitation must allow at least one referral");
        }
        if (invitationCooldown.isNegative() || qualificationWindow.isZero() || qualificationWindow.isNegative()) {
            throw new IllegalArgumentException("the referral durations must be positive");
        }
        if (minimumQualifyingOrderMinorUnits < 0) {
            throw new IllegalArgumentException("the minimum qualifying order cannot be negative");
        }
        if (linkBaseUrl.isBlank()) {
            throw new IllegalArgumentException("the invitation link needs a base address");
        }
    }

    public String linkFor(String token) {
        var base = linkBaseUrl.endsWith("/") ? linkBaseUrl.substring(0, linkBaseUrl.length() - 1) : linkBaseUrl;
        return base + "/" + token;
    }
}
