package com.amansi.referrals.domain;

import java.util.UUID;

public interface ReferralCustomerDataEraser {
    void eraseFor(UUID customerId);
}
