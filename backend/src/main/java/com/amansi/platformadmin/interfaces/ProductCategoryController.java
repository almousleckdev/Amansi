package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.ProductCategoryService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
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
@RequestMapping("/api/v1/admin/product-categories")
public class ProductCategoryController {

    private final ProductCategoryService service;

    public ProductCategoryController(ProductCategoryService service) {
        this.service = service;
    }

    @GetMapping
    public List<ProductCategoryResponse> list() {
        return service.listAll().stream().map(ProductCategoryResponse::from).toList();
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public ProductCategoryResponse create(
            @RequestParam @NotBlank String name, @RequestParam(defaultValue = "0") @PositiveOrZero int displayOrder,
            @RequestParam("logo") MultipartFile logo) {
        return ProductCategoryResponse.from(service.create(name, displayOrder, logo));
    }

    @PutMapping(value = "/{categoryId}/logo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ProductCategoryResponse replaceLogo(@PathVariable UUID categoryId, @RequestParam("logo") MultipartFile logo) {
        return ProductCategoryResponse.from(service.replaceLogo(categoryId, logo));
    }

    @PutMapping("/{categoryId}/name")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void rename(@PathVariable UUID categoryId, @Valid @RequestBody RenameProductCategoryRequest request) {
        service.rename(categoryId, request.name());
    }

    @PutMapping("/{categoryId}/display-order")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reorder(@PathVariable UUID categoryId, @Valid @RequestBody ReorderProductCategoryRequest request) {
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
