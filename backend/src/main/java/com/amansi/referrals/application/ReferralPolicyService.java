package com.amansi.referrals.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.referrals.domain.RewardPolicy;
import com.amansi.referrals.domain.RewardPolicyRepository;
import com.amansi.referrals.domain.RewardSide;
import com.amansi.referrals.domain.RewardTerms;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.EnumMap;
import java.util.Map;
import java.util.UUID;

@Service
public class ReferralPolicyService {

    private static final String RESOURCE = "ReferralRewardPolicy";

    private final RewardPolicyRepository policies;
    private final ReferralMaintenanceService maintenance;
    private final AdminActionAuditor auditor;
    private final TransactionTemplate transaction;
    private final Clock clock;

    ReferralPolicyService(
            RewardPolicyRepository policies, ReferralMaintenanceService maintenance, AdminActionAuditor auditor,
            TransactionTemplate transaction, Clock clock) {
        this.policies = policies;
        this.maintenance = maintenance;
        this.auditor = auditor;
        this.transaction = transaction;
        this.clock = clock;
    }

    @RequiresPermission(Permission.REFERRAL_READ)
    @Transactional(readOnly = true)
    public Map<RewardSide, RewardPolicy> current() {
        var current = new EnumMap<RewardSide, RewardPolicy>(RewardSide.class);
        for (var side : RewardSide.values()) {
            policies.latestOf(side).ifPresent(policy -> current.put(side, policy));
        }
        return current;
    }

    @RequiresPermission(Permission.REFERRAL_MANAGE)
    public RewardPolicy save(RewardSide side, RewardTerms terms) {
        var adminId = auditor.currentAdminId().orElseThrow(() -> new ConflictException("an administrator is required"));
        var saved = transaction.execute(status -> persist(adminId, side, terms));
        maintenance.reevaluateOpenReferrals();
        return saved;
    }

    private RewardPolicy persist(UUID adminId, RewardSide side, RewardTerms terms) {
        policies.lockSide(side);
        var now = clock.instant();
        var policy = policies.latestOf(side)
            .map(latest -> latest.next(terms, adminId, now))
            .orElseGet(() -> RewardPolicy.firstVersion(side, terms, adminId, now));
        policies.insert(policy);
        auditor.record("REFERRAL_REWARD_POLICY_SAVED", RESOURCE, policy.id().toString(), side + " v" + policy.version() + (terms.enabled() ? " enabled" : " disabled"));
        return policy;
    }
}
