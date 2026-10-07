package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.CategoryRef;
import com.amansi.platformadmin.application.CategorySuggestionService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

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

    @PostMapping(value = "/{suggestionId}/approve", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public CategoryRef approve(
            @PathVariable UUID suggestionId, @RequestParam(required = false) UUID parentId,
            @RequestParam(defaultValue = "0") @PositiveOrZero int displayOrder,
            @RequestParam(value = "logo", required = false) MultipartFile logo) {
        return service.approve(suggestionId, parentId, displayOrder, logo);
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

}
