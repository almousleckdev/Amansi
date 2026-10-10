package com.amansi.referrals.interfaces;

import com.amansi.platform.api.ReasonRequest;
import com.amansi.referrals.application.ReferralAdminService;
import com.amansi.referrals.application.ReferralPolicyService;
import com.amansi.referrals.domain.ReferralStatus;
import com.amansi.referrals.domain.RewardSide;
import com.amansi.referrals.domain.RewardTerms;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin")
public class AdminReferralController {

    private static final int MAX_PAGE_SIZE = 100;

    private final ReferralAdminService referrals;
    private final ReferralPolicyService policies;
    private final ReferralResponseMapper mapper;

    AdminReferralController(ReferralAdminService referrals, ReferralPolicyService policies, ReferralResponseMapper mapper) {
        this.referrals = referrals;
        this.policies = policies;
        this.mapper = mapper;
    }

    @GetMapping("/referrals")
    public Page<AdminReferralResponse> search(
            @RequestParam(required = false) @Nullable ReferralStatus status,
            @RequestParam(required = false) @Nullable UUID inviterCustomerId, @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return referrals.search(status, inviterCustomerId, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(mapper::admin);
    }

    @GetMapping("/referrals/{referralId}/events")
    public List<ReferralEventResponse> events(@PathVariable UUID referralId) {
        return referrals.eventsOf(referralId).stream().map(mapper::event).toList();
    }

    @PostMapping("/referrals/{referralId}/reject")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reject(@PathVariable UUID referralId, @Valid @RequestBody ReasonRequest request) {
        referrals.reject(referralId, request.reason());
    }

    @PostMapping("/referral-invitations/{invitationId}/revoke")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void revoke(@PathVariable UUID invitationId, @Valid @RequestBody ReasonRequest request) {
        referrals.revokeInvitation(invitationId, request.reason());
    }

    @GetMapping("/referral-reward-policy")
    public RewardPoliciesResponse policies() {
        var current = policies.current();
        return new RewardPoliciesResponse(
            current.containsKey(RewardSide.INVITER) ? mapper.policy(current.get(RewardSide.INVITER)) : null,
            current.containsKey(RewardSide.INVITEE) ? mapper.policy(current.get(RewardSide.INVITEE)) : null);
    }

    @PutMapping("/referral-reward-policy/{side}")
    public RewardPolicyResponse save(@PathVariable RewardSide side, @Valid @RequestBody RewardPolicyRequest request) {
        var terms = new RewardTerms(
            request.enabled(), request.kind(), request.value(), request.maxDiscountMinorUnits(), request.minimumOrderMinorUnits(),
            request.validDays());
        return mapper.policy(policies.save(side, terms));
    }
}
