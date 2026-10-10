package com.amansi.referrals.domain;

public enum ReferralRefusal {
    NOT_UNLOCKED("Place and receive your first order to invite friends."),
    COOLDOWN("You can create a new invitation later."),
    INVALID_CODE("This invitation code is not valid."),
    EXPIRED("This invitation has expired."),
    REVOKED("This invitation is no longer valid."),
    FULL("This invitation has already reached its maximum number of friends."),
    ALREADY_REFERRED("You have already joined through an invitation."),
    OWN_INVITATION("You cannot use your own invitation."),
    NOT_NEW_CUSTOMER("Invitations are only for customers who have not ordered yet."),
    INVITER_UNAVAILABLE("This invitation is no longer valid.");

    private final String message;

    ReferralRefusal(String message) {
        this.message = message;
    }

    public String message() {
        return message;
    }

    public String code() {
        return "REFERRAL_" + name();
    }
}
