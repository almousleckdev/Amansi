package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.ReviewModerationService;
import com.amansi.reviews.domain.ReportStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/review-reports")
public class AdminReviewReportController {

    private static final int MAX_PAGE_SIZE = 100;

    private final ReviewModerationService service;

    public AdminReviewReportController(ReviewModerationService service) {
        this.service = service;
    }

    @GetMapping
    public Page<ReviewReportResponse> list(
            @RequestParam(required = false) @Nullable ReportStatus status,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.reports(status, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(ReviewReportResponse::from);
    }

    @PostMapping("/{reportId}/resolve")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resolve(@PathVariable UUID reportId, @Valid @RequestBody ResolveReportRequest request) {
        service.resolve(reportId, request.resolution(), request.note());
    }
}
