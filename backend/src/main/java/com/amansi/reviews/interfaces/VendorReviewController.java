package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.reviews.application.VendorReviewService;
import com.amansi.reviews.domain.VendorReviewFilter;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/reviews")
public class VendorReviewController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorReviewService service;

    public VendorReviewController(VendorReviewService service) {
        this.service = service;
    }

    @GetMapping
    public VendorReviewListResponse list(
            @RequestParam(required = false) @Nullable Integer rating,
            @RequestParam(required = false) @Nullable Boolean answered,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return VendorReviewListResponse.from(
            service.list(new VendorReviewFilter(rating, answered), PageRequest.of(page, size, MAX_PAGE_SIZE)));
    }

    @PutMapping("/{reviewId}/reply")
    public ReviewReplyResponse reply(@PathVariable UUID reviewId, @Valid @RequestBody ReplyRequest request) {
        var reply = service.reply(currentStaff(), reviewId, request.body());
        return new ReviewReplyResponse(reply.body(), reply.repliedAt());
    }

    @PostMapping("/{reviewId}/report")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void report(@PathVariable UUID reviewId, @Valid @RequestBody ReportReviewRequest request) {
        service.report(currentStaff(), reviewId, request.reason(), request.details());
    }

    private static UUID currentStaff() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
