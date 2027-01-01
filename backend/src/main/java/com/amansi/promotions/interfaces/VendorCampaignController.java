package com.amansi.promotions.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.promotions.application.VendorCampaignService;
import com.amansi.promotions.application.VendorOfferRemovalService;
import com.amansi.promotions.domain.CampaignFilter;
import com.amansi.promotions.domain.CampaignStatus;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferFilter;
import com.amansi.promotions.domain.OfferKind;
import com.amansi.promotions.domain.OfferStatus;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/campaigns")
public class VendorCampaignController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorCampaignService service;
    private final VendorOfferRemovalService removal;

    public VendorCampaignController(VendorCampaignService service, VendorOfferRemovalService removal) {
        this.service = service;
        this.removal = removal;
    }

    @GetMapping
    public Page<CampaignResponse> list(
            @RequestParam(required = false) @Nullable CampaignStatus status, @RequestParam(required = false) @Nullable String search,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.search(new CampaignFilter(status, null, search, true), PageRequest.of(page, size, MAX_PAGE_SIZE)).map(CampaignResponse::from);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CampaignResponse create(@Valid @RequestBody CampaignRequest request) {
        var staff = AuthenticatedActorContext.current().orElseThrow().accountId();
        return CampaignResponse.from(service.create(staff, request.name(), request.objective(), request.budget(), request.window()));
    }

    @PostMapping("/{id}/pause")
    public CampaignResponse pause(@PathVariable UUID id) {
        return CampaignResponse.from(service.pause(id));
    }

    @PostMapping("/{id}/resume")
    public CampaignResponse resume(@PathVariable UUID id) {
        return CampaignResponse.from(service.resume(id));
    }

    @PostMapping("/{id}/end")
    public CampaignResponse end(@PathVariable UUID id) {
        return CampaignResponse.from(service.end(id));
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable UUID id) {
        removal.remove(OfferKind.CAMPAIGN, id);
    }
}
