package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerSignInMethod;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class CustomerAdminIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @Container
    static GenericContainer<?> redis = new GenericContainer<>(DockerImageName.parse("redis:7-alpine"))
        .withExposedPorts(6379);

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

    @Autowired
    CustomerAdminService service;

    @Autowired
    CustomerAccountRepository repository;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private void actAsReader() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.CUSTOMER_READ)));
    }

    @Test
    void anAdminSearchesCustomersByPhoneAndFiltersBySignInMethod() {
        repository.save(CustomerAccount.registerViaPhone(PhoneNumber.of("+22376001001"), Instant.now()));
        repository.save(CustomerAccount.registerViaGoogle("google-subject-search", Instant.now()));
        actAsReader();

        var byPhone = service.list("7600100", null, null, 0, 20);
        var google = service.list(null, CustomerSignInMethod.GOOGLE, null, 0, 100);

        assertThat(byPhone.items()).extracting(item -> item.phoneNumber()).containsExactly("+22376001001");
        assertThat(byPhone.items().get(0).signInMethods()).containsExactly(CustomerSignInMethod.PHONE);
        assertThat(google.items()).isNotEmpty().allMatch(item -> item.signInMethods().contains(CustomerSignInMethod.GOOGLE));
    }

    @Test
    void listingIsPaginatedAndNewestFirst() {
        for (int index = 0; index < 3; index++) {
            repository.save(CustomerAccount.registerViaPhone(PhoneNumber.of("+2237602000" + index), Instant.now().plusSeconds(index)));
        }
        actAsReader();

        var firstPage = service.list("7602000", null, null, 0, 2);
        var secondPage = service.list("7602000", null, null, 1, 2);

        assertThat(firstPage.total()).isEqualTo(3);
        assertThat(firstPage.items()).extracting(item -> item.phoneNumber()).containsExactly("+22376020002", "+22376020001");
        assertThat(secondPage.items()).extracting(item -> item.phoneNumber()).containsExactly("+22376020000");
    }

    @Test
    void detailReportsPasswordPresenceWithoutExposingCredentials() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22376003001"), Instant.now());
        account.setPasswordHash("hash");
        repository.save(account);
        actAsReader();

        var detail = service.detail(account.id());

        assertThat(detail.hasPassword()).isTrue();
        assertThat(detail.phoneVerified()).isTrue();
        assertThat(detail.registeredAt()).isNotNull();
    }

    @Test
    void anUnknownCustomerIsNotFoundAndInvalidPagingIsAClientError() {
        actAsReader();

        assertThatThrownBy(() -> service.detail(UUID.randomUUID())).isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> service.list(null, null, null, -1, 20)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> service.list(null, null, null, 0, 1000)).isInstanceOf(DomainException.class);
    }

    @Test
    void readingCustomersRequiresThePermission() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.DRIVER_READ)));

        assertThatThrownBy(() -> service.list(null, null, null, 0, 20)).isInstanceOf(AuthorizationDeniedException.class);
    }
}
