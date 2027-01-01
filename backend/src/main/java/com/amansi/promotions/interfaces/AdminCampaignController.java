package com.amansi.promotions.interfaces;

import org.springframework.web.bind.annotation.PutMapping;
import com.amansi.promotions.application.AdminCampaignService;
import com.amansi.promotions.domain.CampaignFilter;
import com.amansi.promotions.domain.CampaignStatus;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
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
@RequestMapping("/api/v1/admin/campaigns")
public class AdminCampaignController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminCampaignService service;

    public AdminCampaignController(AdminCampaignService service) {
        this.service = service;
    }

    @GetMapping
    public Page<CampaignResponse> list(
            @RequestParam(required = false) @Nullable CampaignStatus status, @RequestParam(required = false) @Nullable PromotionOwner owner,
            @RequestParam(required = false) @Nullable String search,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.search(new CampaignFilter(status, owner, search, false), PageRequest.of(page, size, MAX_PAGE_SIZE)).map(CampaignResponse::from);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CampaignResponse create(@Valid @RequestBody CampaignRequest request) {
        return CampaignResponse.from(service.create(request.toDetails(PromotionOwner.PLATFORM)));
    }

    @GetMapping("/overview")
    public CampaignOverviewResponse overview() {
        return CampaignOverviewResponse.from(service.overview());
    }

    @PutMapping("/{id}")
    public CampaignResponse change(@PathVariable UUID id, @Valid @RequestBody CampaignRequest request) {
        return CampaignResponse.from(service.change(id, request.toDetails(PromotionOwner.PLATFORM)));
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
}
