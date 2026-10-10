package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

public record RewardPoliciesResponse(@Nullable RewardPolicyResponse inviter, @Nullable RewardPolicyResponse invitee) {
}
