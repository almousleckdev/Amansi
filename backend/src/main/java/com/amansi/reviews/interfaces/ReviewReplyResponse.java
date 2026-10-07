package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.VendorReply;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record ReviewReplyResponse(String body, Instant repliedAt) {

    static @Nullable ReviewReplyResponse from(@Nullable VendorReply reply) {
        return reply == null ? null : new ReviewReplyResponse(reply.body(), reply.repliedAt());
    }
}
