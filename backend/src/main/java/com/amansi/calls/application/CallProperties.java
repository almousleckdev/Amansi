package com.amansi.calls.application;

import com.amansi.calls.domain.CallLimits;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;
import org.springframework.validation.annotation.Validated;

import java.time.Duration;

@Validated
@ConfigurationProperties(prefix = "amansi.calls")
public record CallProperties(
    @DefaultValue("false") boolean enabled,
    @DefaultValue("PT45S") Duration ring,
    @DefaultValue("PT20S") Duration connect,
    @DefaultValue("PT180S") Duration longest,
    @DefaultValue("PT20S") Duration absence,
    @Positive @DefaultValue("5") int startsAllowed,
    @DefaultValue("PT10M") Duration startsWindow,
    @Positive @DefaultValue("10") int joinsAllowed,
    @DefaultValue("PT1M") Duration joinsWindow) {

    public CallLimits limits() {
        return new CallLimits(ring, connect, longest, absence);
    }
}
