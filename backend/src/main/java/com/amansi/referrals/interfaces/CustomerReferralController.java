package com.amansi.referrals.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.referrals.application.ReferralAttachService;
import com.amansi.referrals.application.ReferralHistoryService;
import com.amansi.referrals.application.ReferralInvitationService;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/referrals")
public class CustomerReferralController {

    private static final int MAX_PAGE_SIZE = 50;

    private final ReferralInvitationService invitations;
    private final ReferralAttachService attachments;
    private final ReferralHistoryService history;
    private final ReferralResponseMapper mapper;

    CustomerReferralController(
            ReferralInvitationService invitations, ReferralAttachService attachments, ReferralHistoryService history,
            ReferralResponseMapper mapper) {
        this.invitations = invitations;
        this.attachments = attachments;
        this.history = history;
        this.mapper = mapper;
    }

    @GetMapping("/invitation")
    public InvitationOverviewResponse overview() {
        return mapper.overview(invitations.overview(customerId()));
    }

    @PostMapping("/invitation")
    @ResponseStatus(HttpStatus.CREATED)
    public InvitationResponse create() {
        return mapper.invitation(invitations.create(customerId()));
    }

    @PostMapping("/attach")
    public AttachResponse attach(@Valid @RequestBody AttachRequest request) {
        return mapper.attach(attachments.attach(customerId(), request.token()));
    }

    @GetMapping
    public Page<ReferralItemResponse> referrals(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return history.historyOf(customerId(), PageRequest.of(page, size, MAX_PAGE_SIZE)).map(mapper::item);
    }

    @GetMapping("/rewards")
    public List<RewardResponse> rewards() {
        return history.rewardsOf(customerId()).stream().map(mapper::reward).toList();
    }

    @GetMapping("/me")
    public ResponseEntity<ReferredByResponse> referredBy() {
        return history.referredBy(customerId())
            .map(view -> ResponseEntity.ok(mapper.referredBy(view)))
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    private static UUID customerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
