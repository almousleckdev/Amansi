package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.FeedbackKind;
import com.amansi.reviews.domain.FeedbackTopic;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record SubmitFeedbackRequest(
    @NotNull FeedbackKind kind,
    @NotNull FeedbackTopic topic,
    @Nullable @Min(1) @Max(5) Integer rating,
    @Nullable @Size(max = 1000) String message) {
}
