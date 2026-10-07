package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.FeedbackStatus;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record CloseFeedbackRequest(@NotNull FeedbackStatus outcome, @Nullable @Size(max = 500) String note) {
}
