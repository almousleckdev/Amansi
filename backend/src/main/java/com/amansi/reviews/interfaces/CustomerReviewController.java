package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.reviews.application.MyReviewQueryService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/customer/reviews")
public class CustomerReviewController {

    private final MyReviewQueryService reviews;

    public CustomerReviewController(MyReviewQueryService reviews) {
        this.reviews = reviews;
    }

    @GetMapping
    public List<MyReviewResponse> mine() {
        var customerId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return reviews.reviewsOf(customerId).stream().map(MyReviewResponse::from).toList();
    }
}
