package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.PromotionSettingsService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/admin/promotion-settings")
public class AdminPromotionSettingsController {

    private final PromotionSettingsService service;

    public AdminPromotionSettingsController(PromotionSettingsService service) {
        this.service = service;
    }

    @GetMapping
    public PromotionSettingsResponse read() {
        return new PromotionSettingsResponse(service.lowPriceLimit());
    }

    @PutMapping
    public PromotionSettingsResponse change(@Valid @RequestBody PromotionSettingsRequest request) {
        return new PromotionSettingsResponse(service.changeLowPriceLimit(request.lowPriceLimit()));
    }
}
