package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DriverFix;
import com.amansi.sharedkernel.GeoPoint;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record LocationReportRequest(
    @NotNull @DecimalMin("-90") @DecimalMax("90") Double latitude,
    @NotNull @DecimalMin("-180") @DecimalMax("180") Double longitude,
    @NotNull @Positive Double accuracyMeters,
    @NotNull Instant recordedAt,
    @Nullable @PositiveOrZero Double speedMetersPerSecond,
    @Nullable @DecimalMin("0") @DecimalMax("360") Double headingDegrees,
    @NotNull Boolean mocked) {

    DriverFix toFix() {
        return new DriverFix(
            GeoPoint.of(latitude, longitude), accuracyMeters, recordedAt, speedMetersPerSecond, headingDegrees, mocked);
    }
}
