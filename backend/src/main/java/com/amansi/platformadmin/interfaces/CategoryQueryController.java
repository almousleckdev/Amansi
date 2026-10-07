package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.CategoryQueryService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/categories")
public class CategoryQueryController {

    private final CategoryQueryService service;

    public CategoryQueryController(CategoryQueryService service) {
        this.service = service;
    }

    @GetMapping
    public List<PublicCategoryResponse> listActive(@RequestParam(required = false) UUID parentId) {
        var categories = parentId == null ? service.activeTopLevel() : service.activeChildrenOf(parentId);
        return categories.stream().map(PublicCategoryResponse::from).toList();
    }

    @GetMapping("/tree")
    public List<CategoryTreeResponse> tree() {
        return service.activeTree().stream().map(CategoryTreeResponse::from).toList();
    }
}
