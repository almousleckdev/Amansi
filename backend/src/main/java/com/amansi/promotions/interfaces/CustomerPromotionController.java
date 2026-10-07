package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.ActivePromotionService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/promotions")
public class CustomerPromotionController {

    private final ActivePromotionService service;

    public CustomerPromotionController(ActivePromotionService service) {
        this.service = service;
    }

    @GetMapping("/active")
    public List<ActivePromotionResponse> active(@RequestParam UUID locationId) {
        return service.at(locationId).stream().map(ActivePromotionResponse::from).toList();
    }
}
