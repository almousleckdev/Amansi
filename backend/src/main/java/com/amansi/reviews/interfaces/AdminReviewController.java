package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.ReviewModerationService;
import com.amansi.reviews.domain.AdminReviewFilter;
import com.amansi.reviews.domain.ReviewVisibility;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/reviews")
public class AdminReviewController {

    private static final int MAX_PAGE_SIZE = 100;

    private final ReviewModerationService service;

    public AdminReviewController(ReviewModerationService service) {
        this.service = service;
    }

    @GetMapping
    public Page<AdminReviewResponse> search(
            @RequestParam(required = false) @Nullable ReviewVisibility visibility,
            @RequestParam(required = false) @Nullable Integer rating,
            @RequestParam(required = false) @Nullable String search,
            @RequestParam(defaultValue = "false") boolean reportedOnly,
            @RequestParam(defaultValue = "false") boolean riderOnly,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        var filter = new AdminReviewFilter(
            visibility, rating, search, reportedOnly, from == null ? null : from.atStartOfDay(ZoneOffset.UTC).toInstant(),
            to == null ? null : to.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant(), riderOnly);
        return service.search(filter, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(AdminReviewResponse::from);
    }

    @PostMapping("/{reviewId}/hide")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void hide(@PathVariable UUID reviewId, @Valid @RequestBody HideReviewRequest request) {
        service.hide(reviewId, request.reason());
    }

    @PostMapping("/{reviewId}/restore")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void restore(@PathVariable UUID reviewId) {
        service.restore(reviewId);
    }
}
