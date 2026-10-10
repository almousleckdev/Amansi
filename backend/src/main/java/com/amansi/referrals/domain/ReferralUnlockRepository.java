package com.amansi.referrals.domain;

import java.time.Instant;
import java.util.UUID;

public interface ReferralUnlockRepository {

    boolean unlock(UUID customerId, Instant now);
}
