package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.reviews.application.ReviewService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/orders/{orderId}/review")
public class OrderReviewController {

    private final ReviewService reviews;

    public OrderReviewController(ReviewService reviews) {
        this.reviews = reviews;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public SubmittedReviewResponse write(@PathVariable UUID orderId, @Valid @RequestBody ReviewRequest request) {
        var review = reviews.write(
            currentCustomerId(), orderId, request.rating(), request.comment(), request.driverRating(),
            request.driverComment(), request.imageUrls());
        return SubmittedReviewResponse.from(review);
    }

    @GetMapping
    public SubmittedReviewResponse get(@PathVariable UUID orderId) {
        return SubmittedReviewResponse.from(reviews.reviewOf(currentCustomerId(), orderId));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
