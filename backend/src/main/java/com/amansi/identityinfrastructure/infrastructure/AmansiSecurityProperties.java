package com.amansi.identityinfrastructure.infrastructure;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "amansi.security")
public record AmansiSecurityProperties(

    @NotBlank
    @Size(min = 32)
    String jwtSecret
) {
}
