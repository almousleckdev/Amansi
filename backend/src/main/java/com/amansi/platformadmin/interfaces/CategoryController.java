package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.platformadmin.application.CategoryService;
import com.amansi.platformadmin.domain.Category;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/categories")
public class CategoryController {

    private final CategoryService service;
    private final CategoryQueryService queryService;

    public CategoryController(CategoryService service, CategoryQueryService queryService) {
        this.service = service;
        this.queryService = queryService;
    }

    @GetMapping
    public List<ManagedCategoryResponse> list() {
        return queryService.listManaged().stream().map(ManagedCategoryResponse::from).toList();
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public CategoryResponse create(
            @RequestParam(required = false) UUID parentId,
            @RequestParam @NotBlank @Size(max = Category.MAX_NAME_LENGTH) String name,
            @RequestParam(required = false) @Size(max = Category.MAX_DESCRIPTION_LENGTH) String description,
            @RequestParam(value = "icon", required = false) MultipartFile icon,
            @RequestParam(value = "image", required = false) MultipartFile image) {
        return CategoryResponse.from(service.create(parentId, name, description, icon, image));
    }

    @PutMapping("/{categoryId}")
    public CategoryResponse update(@PathVariable UUID categoryId, @Valid @RequestBody UpdateCategoryRequest request) {
        return CategoryResponse.from(service.update(categoryId, request.name(), request.description(), request.parentId()));
    }

    @PutMapping("/{categoryId}/business-types")
    public CategoryResponse replaceBusinessTypes(
            @PathVariable UUID categoryId, @Valid @RequestBody ReplaceCategoryBusinessTypesRequest request) {
        return CategoryResponse.from(service.replaceBusinessTypes(categoryId, request.businessTypes()));
    }

    @PutMapping("/order")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reorder(@Valid @RequestBody ReorderCategoriesRequest request) {
        service.reorder(request.parentId(), request.orderedIds());
    }

    @PutMapping(value = "/{categoryId}/icon", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public CategoryResponse replaceIcon(@PathVariable UUID categoryId, @RequestParam("icon") MultipartFile icon) {
        return CategoryResponse.from(service.replaceIcon(categoryId, icon));
    }

    @PutMapping(value = "/{categoryId}/image", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public CategoryResponse replaceImage(@PathVariable UUID categoryId, @RequestParam("image") MultipartFile image) {
        return CategoryResponse.from(service.replaceImage(categoryId, image));
    }

    @DeleteMapping("/{categoryId}/image")
    public CategoryResponse removeImage(@PathVariable UUID categoryId) {
        return CategoryResponse.from(service.removeImage(categoryId));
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

    @DeleteMapping("/{categoryId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID categoryId) {
        service.delete(categoryId);
    }
}
