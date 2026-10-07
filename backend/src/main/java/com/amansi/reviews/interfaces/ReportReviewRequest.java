package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.ReportReason;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record ReportReviewRequest(@NotNull ReportReason reason, @Nullable @Size(max = 500) String details) {
}
