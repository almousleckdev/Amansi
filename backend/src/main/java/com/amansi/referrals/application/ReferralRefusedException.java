package com.amansi.referrals.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.referrals.domain.ReferralRefusal;

import java.util.Map;

public class ReferralRefusedException extends ConflictException {

    private final ReferralRefusal refusal;

    public ReferralRefusedException(ReferralRefusal refusal) {
        this(refusal, Map.of());
    }

    public ReferralRefusedException(ReferralRefusal refusal, Map<String, Object> properties) {
        super(refusal.message(), refusal.code(), properties);
        this.refusal = refusal;
    }

    public ReferralRefusal refusal() {
        return refusal;
    }
}
