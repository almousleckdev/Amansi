package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.CategoryService;
import com.amansi.platformadmin.domain.CategoryKind;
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
    public List<CategoryResponse> listActive(@RequestParam CategoryKind kind) {
        return service.listActiveByKind(kind).stream().map(CategoryResponse::from).toList();
    }
}
