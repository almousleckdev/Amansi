package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.ProductCategoryService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/product-categories")
public class ProductCategoryQueryController {

    private final ProductCategoryService service;

    public ProductCategoryQueryController(ProductCategoryService service) {
        this.service = service;
    }

    @GetMapping
    public List<ProductCategoryResponse> listActive() {
        return service.listActive().stream().map(ProductCategoryResponse::from).toList();
    }
}
