package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.CategoryService;
import com.amansi.platformadmin.domain.CategoryKind;
import com.amansi.sharedkernel.BusinessType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/categories")
public class CategoryQueryController {

    private final CategoryService service;

    public CategoryQueryController(CategoryService service) {
        this.service = service;
    }

    @GetMapping
    public List<CategoryResponse> listActive(
            @RequestParam CategoryKind kind, @RequestParam(required = false) BusinessType businessType) {
        var categories = businessType == null
            ? service.listActiveByKind(kind)
            : service.listActiveByKindRecommendedFor(kind, businessType);
        return categories.stream().map(CategoryResponse::from).toList();
    }
}
