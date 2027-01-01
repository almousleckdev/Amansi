package com.amansi.promotions.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.promotions.application.PromotionPreviewService;
import com.amansi.promotions.application.VendorOfferRemovalService;
import com.amansi.promotions.application.VendorPromotionService;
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
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/promotions")
public class VendorPromotionController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorPromotionService service;
    private final VendorOfferRemovalService removal;
    private final PromotionPreviewService previews;

    public VendorPromotionController(
            VendorPromotionService service, VendorOfferRemovalService removal, PromotionPreviewService previews) {
        this.service = service;
        this.removal = removal;
        this.previews = previews;
    }

    @GetMapping
    public Page<PromotionResponse> list(
            @RequestParam(required = false) @Nullable OfferStatus status, @RequestParam(required = false) @Nullable String search,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.search(new OfferFilter(status, null, null, search, true), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(PromotionResponse::from);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PromotionResponse create(@Valid @RequestBody PromotionRequest request) {
        return PromotionResponse.from(service.create(currentStaff(), request.toDetails(PromotionOwner.VENDOR)));
    }

    @PostMapping("/preview")
    public PromotionPreviewResponse preview(@Valid @RequestBody PromotionRequest request) {
        return PromotionPreviewResponse.from(previews.preview(request.toDetails(PromotionOwner.VENDOR)));
    }

    @PutMapping("/{id}")
    public PromotionResponse update(@PathVariable UUID id, @Valid @RequestBody PromotionRequest request) {
        return PromotionResponse.from(service.update(id, request.toDetails(PromotionOwner.VENDOR), request.choosesDishes()));
    }

    @PostMapping("/{id}/submit")
    public PromotionResponse submit(@PathVariable UUID id) {
        return PromotionResponse.from(service.submit(id));
    }

    @PostMapping("/{id}/pause")
    public PromotionResponse pause(@PathVariable UUID id) {
        return PromotionResponse.from(service.pause(id));
    }

    @PostMapping("/{id}/resume")
    public PromotionResponse resume(@PathVariable UUID id) {
        return PromotionResponse.from(service.resume(id));
    }

    @PostMapping("/{id}/end")
    public PromotionResponse end(@PathVariable UUID id) {
        return PromotionResponse.from(service.end(id));
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable UUID id) {
        removal.remove(OfferKind.PROMOTION, id);
    }

    private static UUID currentStaff() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
