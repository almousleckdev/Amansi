package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.reviews.application.VisitReviewService;
import com.amansi.reviews.application.VisitToReviewQueryService;
import com.amansi.reviews.domain.VisitMarks;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/visits-to-review")
public class VisitReviewController {

    private final VisitReviewService reviews;
    private final VisitToReviewQueryService visits;

    public VisitReviewController(VisitReviewService reviews, VisitToReviewQueryService visits) {
        this.reviews = reviews;
        this.visits = visits;
    }

    @GetMapping
    public List<VisitToReviewResponse> toReview() {
        return visits.toReview(currentCustomerId()).stream().map(VisitToReviewResponse::from).toList();
    }

    @PostMapping("/{visitId}/review")
    @ResponseStatus(HttpStatus.CREATED)
    public SubmittedReviewResponse write(@PathVariable UUID visitId, @Valid @RequestBody VisitReviewRequest request) {
        var marks = VisitMarks.of(request.foodRating(), request.serviceRating(), request.atmosphereRating());
        return SubmittedReviewResponse.from(reviews.write(
            currentCustomerId(), visitId, request.rating(), marks, request.comment(), request.imageUrls()));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
