package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.ReviewQueryService;
import com.amansi.reviews.domain.ReviewFilter;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/storefront/locations/{locationId}/reviews")
public class ReviewController {

    private static final int MAX_PAGE_SIZE = 50;

    private final ReviewQueryService reviews;

    public ReviewController(ReviewQueryService reviews) {
        this.reviews = reviews;
    }

    @GetMapping
    public ReviewsResponse list(
            @PathVariable UUID locationId,
            @RequestParam(required = false) @Nullable String filter,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ReviewsResponse.from(
            reviews.reviewsOf(locationId, ReviewFilter.parse(filter), PageRequest.of(page, size, MAX_PAGE_SIZE)));
    }
}
