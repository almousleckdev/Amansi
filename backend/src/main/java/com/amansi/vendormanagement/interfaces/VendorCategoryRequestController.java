package com.amansi.vendormanagement.interfaces;

import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.CategorySuggestionService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/category-requests")
public class VendorCategoryRequestController {

    private final CategorySuggestionService service;

    public VendorCategoryRequestController(CategorySuggestionService service) {
        this.service = service;
    }

    @GetMapping
    public List<CategoryRequestResponse> list() {
        return service.listRequestsOf(currentBusinessId()).stream().map(CategoryRequestResponse::from).toList();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CategoryRequestResponse create(@Valid @RequestBody CreateCategoryRequestRequest request) {
        return CategoryRequestResponse.from(service.requestCategory(request.kind(), request.name(), currentBusinessId()));
    }

    private UUID currentBusinessId() {
        return TenantContext.current().orElseThrow(MissingTenantContextException::new).value();
    }

}
