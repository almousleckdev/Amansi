package com.amansi.identityinfrastructure.infrastructure;

import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
@Profile("prod")
class ProductionSecretsGuard {

    private static final String DEV_JWT_SECRET = "amansi-local-dev-jwt-secret-key-must-be-32-chars-long";

    private final Map<String, String> secretsByName;
    private final Map<String, String> knownDevelopmentValues = Map.of(
        "amansi.security.jwt-secret", DEV_JWT_SECRET,
        "spring.datasource.password", "amansi_app",
        "spring.flyway.password", "postgres",
        "amansi.admin-datasource.password", "amansi_admin");

    ProductionSecretsGuard(
            AmansiSecurityProperties security,
            @Value("${spring.datasource.password}") String applicationDatabasePassword,
            @Value("${spring.flyway.password}") String migrationDatabasePassword,
            @Value("${amansi.admin-datasource.password}") String adminDatabasePassword) {
        this.secretsByName = Map.of(
            "amansi.security.jwt-secret", security.jwtSecret(),
            "spring.datasource.password", applicationDatabasePassword,
            "spring.flyway.password", migrationDatabasePassword,
            "amansi.admin-datasource.password", adminDatabasePassword);
    }

    @PostConstruct
    void rejectDevelopmentSecrets() {
        secretsByName.forEach((name, value) -> {
            if (value.equals(knownDevelopmentValues.get(name))) {
                throw new IllegalStateException(name + " is still the development default; set a real secret before running in prod");
            }
        });
    }
}
