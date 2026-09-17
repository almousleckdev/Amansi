package com.amansi.identityinfrastructure.infrastructure;

import jakarta.validation.ConstraintViolation;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;

import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class AmansiSecurityPropertiesTests {

    private final Validator validator = Validation.buildDefaultValidatorFactory().getValidator();

    @Test
    void rejectsBlankJwtSecret() {
        var properties = new AmansiSecurityProperties("");
        Set<ConstraintViolation<AmansiSecurityProperties>> violations = validator.validate(properties);
        assertThat(violations).isNotEmpty();
    }

    @Test
    void rejectsJwtSecretShorterThan32Characters() {
        var properties = new AmansiSecurityProperties("too-short");
        Set<ConstraintViolation<AmansiSecurityProperties>> violations = validator.validate(properties);
        assertThat(violations).isNotEmpty();
    }

    @Test
    void acceptsA32CharacterOrLongerSecret() {
        var properties = new AmansiSecurityProperties("a".repeat(32));
        Set<ConstraintViolation<AmansiSecurityProperties>> violations = validator.validate(properties);
        assertThat(violations).isEmpty();
    }
}
