package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.util.LinkedHashSet;
import java.util.List;
import java.util.UUID;

public final class ReviewImages {

    public static final int MAX_IMAGES = 4;
    public static final int MAX_URL_LENGTH = 500;

    private ReviewImages() {
    }

    public static List<String> ownedBy(UUID customerId, @Nullable List<String> urls) {
        if (urls == null || urls.isEmpty()) {
            return List.of();
        }
        var unique = new LinkedHashSet<String>();
        for (var url : urls) {
            unique.add(requireOwned(customerId, url));
        }
        if (unique.size() > MAX_IMAGES) {
            throw new IllegalArgumentException("a review can have at most " + MAX_IMAGES + " photos");
        }
        return List.copyOf(unique);
    }

    private static String requireOwned(UUID customerId, String url) {
        var trimmed = url.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_URL_LENGTH || !trimmed.startsWith("https://")
                || !trimmed.contains("/" + customerId + "/")) {
            throw new IllegalArgumentException("a review photo must be one you uploaded yourself");
        }
        return trimmed;
    }
}
