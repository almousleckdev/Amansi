package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.CategorySuggestionService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/category-suggestions")
public class CategorySuggestionController {

    private final CategorySuggestionService service;

    public CategorySuggestionController(CategorySuggestionService service) {
        this.service = service;
    }

    @GetMapping
    public List<CategorySuggestionResponse> listPending() {
        return service.listPending().stream().map(CategorySuggestionResponse::from).toList();
    }

    @PostMapping("/{suggestionId}/approve")
    public CategoryResponse approve(@PathVariable UUID suggestionId, @Valid @RequestBody ApproveRequest request) {
        return CategoryResponse.from(service.approve(suggestionId, request.displayOrder()));
    }

    @PostMapping("/{suggestionId}/reject")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reject(@PathVariable UUID suggestionId, @RequestBody(required = false) RejectRequest request) {
        service.reject(suggestionId, request == null ? null : request.note());
    }

    @PostMapping("/{suggestionId}/merge")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void merge(@PathVariable UUID suggestionId, @Valid @RequestBody MergeRequest request) {
        service.mergeInto(suggestionId, request.existingCategoryId());
    }

    public record ApproveRequest(@PositiveOrZero int displayOrder) {
    }

    public record RejectRequest(String note) {
    }

    public record MergeRequest(@NotNull UUID existingCategoryId) {
    }
}
