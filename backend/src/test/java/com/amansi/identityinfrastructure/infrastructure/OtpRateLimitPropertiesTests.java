package com.amansi.identityinfrastructure.infrastructure;

import jakarta.validation.ConstraintViolation;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class OtpRateLimitPropertiesTests {

    private final Validator validator = Validation.buildDefaultValidatorFactory().getValidator();

    @Test
    void rejectsANonPositiveLimit() {
        var properties = new OtpRateLimitProperties(0, Duration.ofMinutes(10), 300, Duration.ofMinutes(10), 2000);
        Set<ConstraintViolation<OtpRateLimitProperties>> violations = validator.validate(properties);
        assertThat(violations).isNotEmpty();
    }

    @Test
    void rejectsANullWindow() {
        var properties = new OtpRateLimitProperties(10, null, 300, Duration.ofMinutes(10), 2000);
        Set<ConstraintViolation<OtpRateLimitProperties>> violations = validator.validate(properties);
        assertThat(violations).isNotEmpty();
    }

    @Test
    void acceptsSensibleValues() {
        var properties = new OtpRateLimitProperties(10, Duration.ofMinutes(10), 300, Duration.ofMinutes(10), 2000);
        Set<ConstraintViolation<OtpRateLimitProperties>> violations = validator.validate(properties);
        assertThat(violations).isEmpty();
    }
}
