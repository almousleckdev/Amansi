package com.amansi.reviews.domain;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.LinkedHashMap;
import java.util.Map;

public record RatingSummary(long count, double average, Map<Integer, Long> distribution) {

    public RatingSummary {
        distribution = java.util.Collections.unmodifiableMap(new LinkedHashMap<>(distribution));
    }

    public static RatingSummary empty() {
        return of(Map.of());
    }

    public static RatingSummary of(Map<Integer, Long> countsByStars) {
        var distribution = new LinkedHashMap<Integer, Long>();
        long count = 0;
        long stars = 0;
        for (var star = Rating.MAX; star >= Rating.MIN; star--) {
            var starCount = countsByStars.getOrDefault(star, 0L);
            distribution.put(star, starCount);
            count += starCount;
            stars += (long) star * starCount;
        }
        var average = count == 0
            ? 0.0
            : BigDecimal.valueOf(stars).divide(BigDecimal.valueOf(count), 1, RoundingMode.HALF_UP).doubleValue();
        return new RatingSummary(count, average, distribution);
    }

    public boolean hasReviews() {
        return count > 0;
    }
}
