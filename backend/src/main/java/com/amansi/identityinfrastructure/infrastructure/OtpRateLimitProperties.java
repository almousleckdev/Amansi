package com.amansi.identityinfrastructure.infrastructure;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "amansi.otp")
public record OtpRateLimitProperties(

    @Positive
    int perIpLimit,

    @NotNull
    Duration perIpWindow,

    @Positive
    int globalLimit,

    @NotNull
    Duration globalWindow,

    @Positive
    int dailySendCeiling
) {
}
