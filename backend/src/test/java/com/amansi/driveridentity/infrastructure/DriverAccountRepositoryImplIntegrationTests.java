package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class DriverAccountRepositoryImplIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @Autowired
    DriverAccountRepository repository;

    @Test
    void savingThenFindingByIdRoundTrips() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000010"), Instant.now());

        repository.save(account);
        Optional<DriverAccount> found = repository.findById(account.id());

        assertThat(found).isPresent();
        assertThat(found.get().status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void findingByPhoneNumberWorks() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000011"), Instant.now());
        repository.save(account);

        Optional<DriverAccount> found = repository.findByPhoneNumber(PhoneNumber.of("+22373000011"));

        assertThat(found).isPresent();
        assertThat(found.get().id()).isEqualTo(account.id());
    }

    @Test
    void statusChangesPersistAcrossSaves() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000012"), Instant.now());
        repository.save(account);

        account.approve();
        repository.save(account);

        Optional<DriverAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void findingByUnknownIdReturnsEmpty() {
        Optional<DriverAccount> found = repository.findById(UUID.randomUUID());

        assertThat(found).isEmpty();
    }
}
