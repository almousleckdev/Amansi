package com.amansi.vendormanagement.interfaces;

import com.amansi.platform.api.DomainException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.CategorySuggestionService;
import com.amansi.platformadmin.application.CategorySuggestionService.CategoryRequestView;
import com.amansi.platformadmin.domain.CategoryKind;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/category-requests")
public class VendorCategoryRequestController {

    private static final Set<CategoryKind> REQUESTABLE_KINDS = Set.of(CategoryKind.CUISINE, CategoryKind.MENU);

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
        if (!REQUESTABLE_KINDS.contains(request.kind())) {
            throw new DomainException("vendors can only request cuisine or menu categories");
        }
        return CategoryRequestResponse.from(service.requestCategory(request.kind(), request.name(), currentBusinessId()));
    }

    private UUID currentBusinessId() {
        return TenantContext.current().orElseThrow(MissingTenantContextException::new).value();
    }

    public record CreateCategoryRequestRequest(@NotNull CategoryKind kind, @NotBlank @Size(max = 80) String name) {
    }

    public record CategoryRequestResponse(
            UUID id, String kind, String name, String status, @Nullable String reviewNote, Instant createdAt) {

        static CategoryRequestResponse from(CategoryRequestView view) {
            return new CategoryRequestResponse(
                view.id(), view.kind().name(), view.name(), view.status(), view.reviewNote(), view.createdAt());
        }
    }
}
