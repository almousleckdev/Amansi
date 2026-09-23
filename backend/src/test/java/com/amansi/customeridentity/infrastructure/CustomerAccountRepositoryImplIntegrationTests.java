package com.amansi.customeridentity.infrastructure;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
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
class CustomerAccountRepositoryImplIntegrationTests {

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
    CustomerAccountRepository repository;

    @Test
    void savingThenFindingByIdRoundTrips() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000020"), Instant.now());

        repository.save(account);
        Optional<CustomerAccount> found = repository.findById(account.id());

        assertThat(found).isPresent();
        assertThat(found.get().phoneNumber()).isEqualTo(PhoneNumber.of("+22370000020"));
        assertThat(found.get().phoneVerified()).isTrue();
    }

    @Test
    void findingByPhoneNumberWorks() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000021"), Instant.now());
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByPhoneNumber(PhoneNumber.of("+22370000021"));

        assertThat(found).isPresent();
        assertThat(found.get().id()).isEqualTo(account.id());
    }

    @Test
    void findingByGoogleSubjectWorks() {
        var account = CustomerAccount.registerViaGoogle("google-sub-integration-1", Instant.now());
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByGoogleSubject("google-sub-integration-1");

        assertThat(found).isPresent();
        assertThat(found.get().phoneVerified()).isFalse();
    }

    @Test
    void findingByAppleSubjectWorks() {
        var account = CustomerAccount.registerViaApple("apple-sub-integration-1", Instant.now());
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByAppleSubject("apple-sub-integration-1");

        assertThat(found).isPresent();
    }

    @Test
    void findingByUnknownIdReturnsEmpty() {
        Optional<CustomerAccount> found = repository.findById(UUID.randomUUID());

        assertThat(found).isEmpty();
    }

    @Test
    void updatingAnExistingAccountPersistsTheChange() {
        var account = CustomerAccount.registerViaGoogle("google-sub-integration-2", Instant.now());
        repository.save(account);

        account.verifyPhone(PhoneNumber.of("+22370000022"));
        repository.save(account);

        Optional<CustomerAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().phoneVerified()).isTrue();
        assertThat(found.get().phoneNumber()).isEqualTo(PhoneNumber.of("+22370000022"));
    }

    @Test
    void settingAPasswordHashPersistsAcrossASaveAndReload() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000023"), Instant.now());
        repository.save(account);

        account.setPasswordHash("a-bcrypt-hash");
        repository.save(account);

        Optional<CustomerAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().hasPassword()).isTrue();
        assertThat(found.get().passwordHash()).isEqualTo("a-bcrypt-hash");
    }
}
