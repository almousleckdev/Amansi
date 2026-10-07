package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.ReportResolution;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record ResolveReportRequest(@NotNull ReportResolution resolution, @Nullable @Size(max = 500) String note) {
}
