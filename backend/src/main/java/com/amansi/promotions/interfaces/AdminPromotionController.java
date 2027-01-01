package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.AdminPromotionService;
import com.amansi.promotions.domain.CampaignFilter;
import com.amansi.promotions.domain.CampaignStatus;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferFilter;
import com.amansi.promotions.domain.OfferStatus;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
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
@RequestMapping("/api/v1/admin/promotions")
public class AdminPromotionController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminPromotionService service;

    public AdminPromotionController(AdminPromotionService service) {
        this.service = service;
    }

    @GetMapping
    public Page<PromotionResponse> list(
            @RequestParam(required = false) @Nullable OfferStatus status, @RequestParam(required = false) @Nullable PromotionOwner owner,
            @RequestParam(required = false) @Nullable FundingParty funding, @RequestParam(required = false) @Nullable String search,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.search(new OfferFilter(status, owner, funding, search, false), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(PromotionResponse::from);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PromotionResponse create(@Valid @RequestBody PromotionRequest request) {
        return PromotionResponse.from(service.create(request.toDetails(PromotionOwner.PLATFORM)));
    }

    @PutMapping("/{id}")
    public PromotionResponse update(@PathVariable UUID id, @Valid @RequestBody PromotionRequest request) {
        return PromotionResponse.from(service.update(id, request.toDetails(PromotionOwner.PLATFORM)));
    }

    @PostMapping("/{id}/activate")
    public PromotionResponse activate(@PathVariable UUID id) {
        return PromotionResponse.from(service.activate(id));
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

    @PostMapping("/{id}/approve")
    public PromotionResponse approve(@PathVariable UUID id) {
        return PromotionResponse.from(service.approve(id));
    }

    @PostMapping("/{id}/reject")
    public PromotionResponse reject(@PathVariable UUID id, @Valid @RequestBody RejectOfferRequest request) {
        return PromotionResponse.from(service.reject(id, request.reason()));
    }
}
