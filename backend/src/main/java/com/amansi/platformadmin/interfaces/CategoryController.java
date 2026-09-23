package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.CategoryService;
import com.amansi.platformadmin.domain.CategoryKind;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/categories")
public class CategoryController {

    private final CategoryService service;

    public CategoryController(CategoryService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CategoryResponse create(@Valid @RequestBody CreateCategoryRequest request) {
        return CategoryResponse.from(service.create(request.kind(), request.name(), request.displayOrder()));
    }

    @GetMapping
    public List<CategoryResponse> list(@RequestParam CategoryKind kind) {
        return service.listByKind(kind).stream().map(CategoryResponse::from).toList();
    }

    @PutMapping("/{categoryId}/name")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void rename(@PathVariable UUID categoryId, @Valid @RequestBody RenameCategoryRequest request) {
        service.rename(categoryId, request.name());
    }

    @PutMapping("/{categoryId}/display-order")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reorder(@PathVariable UUID categoryId, @Valid @RequestBody ReorderCategoryRequest request) {
        service.reorder(categoryId, request.displayOrder());
    }

    @PostMapping("/{categoryId}/deprecate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deprecate(@PathVariable UUID categoryId) {
        service.deprecate(categoryId);
    }

    @PostMapping("/{categoryId}/reactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reactivate(@PathVariable UUID categoryId) {
        service.reactivate(categoryId);
    }
}
