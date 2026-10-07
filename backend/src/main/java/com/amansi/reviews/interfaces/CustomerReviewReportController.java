package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.reviews.application.ReviewReportService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/reviews/{reviewId}/report")
public class CustomerReviewReportController {

    private final ReviewReportService service;

    public CustomerReviewReportController(ReviewReportService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void report(@PathVariable UUID reviewId, @Valid @RequestBody ReportReviewRequest request) {
        var customerId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.reportAsCustomer(customerId, reviewId, request.reason(), request.details());
    }
}
