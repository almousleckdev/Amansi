package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.application.DriverAuthenticationService;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.driveridentity.domain.VehicleType;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.AuditLogFilter;
import com.amansi.platformadmin.domain.AuditResult;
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
class DriverApplicationReviewIntegrationTests {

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
    DriverApplicationReviewService reviewService;

    @Autowired
    DriverAuthenticationService authenticationService;

    @Autowired
    AuditLogService auditLogService;

    @Autowired
    DriverAccountRepository accountRepository;

    @Autowired
    DriverProfileRepository profileRepository;

    private static final Set<Permission> ALL_DRIVER_PERMISSIONS = Set.of(
        Permission.DRIVER_READ, Permission.DRIVER_APPROVE, Permission.DRIVER_REJECT, Permission.DRIVER_SUSPEND,
        Permission.DRIVER_REACTIVATE, Permission.DRIVER_DEACTIVATE, Permission.DRIVER_DELETE);

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private void actAsAdmin(Set<Permission> permissions) {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), permissions));
    }

    private DriverAccount newAccount(String phone, boolean submitted) {
        var account = accountRepository.save(DriverAccount.registerViaPhone(PhoneNumber.of(phone), Instant.now()));
        var profile = DriverProfile.startFor(account.id(), Instant.now());
        if (submitted) {
            profile.updatePersonalInfo("Aminata", "Diallo", "District de Bamako", "Bamako");
            profile.updateDetails("ID-123456", VehicleType.BICYCLE, "", "");
            profile.attachDocument(DocumentType.PROFILE_PHOTO, "https://files/photo.jpg");
            profile.attachDocument(DocumentType.NATIONAL_ID_FRONT, "https://files/id-front.jpg");
            profile.attachDocument(DocumentType.NATIONAL_ID_BACK, "https://files/id-back.jpg");
            profile.attachDocument(DocumentType.LICENSE_FRONT, "https://files/lic-front.jpg");
            profile.attachDocument(DocumentType.LICENSE_BACK, "https://files/lic-back.jpg");
            profile.updateEmergencyContact("Fatou Diallo", "Sister", "+22370000001", null);
            profile.acceptTerms(Instant.now());
            profile.acceptPrivacy(Instant.now());
            profile.acceptCodeOfConduct(Instant.now());
            profile.declareGoodStanding();
            profile.submit(Instant.now());
        }
        profileRepository.save(profile);
        return account;
    }

    @Test
    void anAdminSeesTheSubmittedApplicationWithDocumentsAndContact() {
        var account = newAccount("+22370100001", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);

        var detail = reviewService.detail(account.id());

        assertThat(detail.summary().fullName()).isEqualTo("Aminata Diallo");
        assertThat(detail.summary().submitted()).isTrue();
        assertThat(detail.documents().nationalIdFrontUrl()).isEqualTo("https://files/id-front.jpg");
        assertThat(detail.emergencyContact().name()).isEqualTo("Fatou Diallo");
        assertThat(reviewService.list()).anyMatch(item -> item.id().equals(account.id()));
    }

    @Test
    void aSubmittedApplicationCanBeApprovedSuspendedAndReactivated() {
        var account = newAccount("+22370100002", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);

        reviewService.approve(account.id());
        assertThat(reviewService.detail(account.id()).summary().status()).isEqualTo(DriverAccountStatus.APPROVED);

        reviewService.suspend(account.id(), "Late deliveries.");
        var suspended = reviewService.detail(account.id()).summary();
        assertThat(suspended.status()).isEqualTo(DriverAccountStatus.SUSPENDED);
        assertThat(suspended.statusReason()).isEqualTo("Late deliveries.");

        reviewService.reactivate(account.id());
        var reactivated = reviewService.detail(account.id()).summary();
        assertThat(reactivated.status()).isEqualTo(DriverAccountStatus.APPROVED);
        assertThat(reactivated.statusReason()).isNull();
    }

    @Test
    void anApplicationThatWasNeverSubmittedCannotBeApproved() {
        var account = newAccount("+22370100003", false);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);

        assertThatThrownBy(() -> reviewService.approve(account.id())).isInstanceOf(DomainException.class);
    }

    @Test
    void rejectingIsOnlyPossibleWhilePending() {
        var account = newAccount("+22370100004", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.approve(account.id());

        assertThatThrownBy(() -> reviewService.reject(account.id(), "Reason")).isInstanceOf(DomainException.class);
    }

    @Test
    void aRejectedDriverCanSeeWhyTheyWereRejected() {
        var account = newAccount("+22370100006", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);

        reviewService.reject(account.id(), "  Your driving licence photo is unreadable.  ");

        assertThat(reviewService.detail(account.id()).summary().statusReason())
            .isEqualTo("Your driving licence photo is unreadable.");
        var status = authenticationService.statusOf(account.id());
        assertThat(status.status()).isEqualTo(DriverAccountStatus.REJECTED);
        assertThat(status.statusReason()).isEqualTo("Your driving licence photo is unreadable.");
    }

    @Test
    void rejectingWithoutAReasonIsRefused() {
        var account = newAccount("+22370100007", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);

        assertThatThrownBy(() -> reviewService.reject(account.id(), "   ")).isInstanceOf(IllegalArgumentException.class);
        assertThat(reviewService.detail(account.id()).summary().status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void eachReviewActionRequiresItsOwnPermission() {
        var account = newAccount("+22370100005", true);
        actAsAdmin(Set.of(Permission.DRIVER_READ));

        assertThatThrownBy(() -> reviewService.approve(account.id())).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> reviewService.reject(account.id(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> reviewService.suspend(account.id(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> reviewService.reactivate(account.id())).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> reviewService.deactivate(account.id(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> reviewService.delete(account.id(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void anAdminCanDeactivateAndThenDeleteADriverWithReasonsAndEachActionIsAudited() {
        var account = newAccount("+22370100010", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.approve(account.id());

        reviewService.deactivate(account.id(), "Left the platform.");
        var deactivated = authenticationService.statusOf(account.id());
        assertThat(deactivated.status()).isEqualTo(DriverAccountStatus.DEACTIVATED);
        assertThat(deactivated.statusReason()).isEqualTo("Left the platform.");

        reviewService.delete(account.id(), "Confirmed fraud.");
        assertThat(reviewService.detail(account.id()).summary().status()).isEqualTo(DriverAccountStatus.DELETED);

        actAsAdmin(Set.of(Permission.AUDIT_LOG_READ));
        var audited = auditLogService.search(
            new AuditLogFilter(null, null, "DriverAccount", AuditResult.SUCCESS, null, null), 0, 100).entries().stream()
            .map(view -> view.entry())
            .filter(entry -> account.id().toString().equals(entry.resourceId()))
            .toList();
        assertThat(audited).extracting(entry -> entry.action())
            .containsExactlyInAnyOrder("DRIVER_APPROVED", "DRIVER_DEACTIVATED", "DRIVER_DELETED");
        assertThat(audited).filteredOn(entry -> entry.action().equals("DRIVER_DELETED"))
            .extracting(entry -> entry.metadata()).containsExactly("Confirmed fraud.");
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        assertThatThrownBy(() -> reviewService.reactivate(account.id())).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> reviewService.suspend(account.id(), "Reason")).isInstanceOf(DomainException.class);
    }

    @Test
    void suspendingWithoutAReasonIsRefusedAndLeavesTheDriverApproved() {
        var account = newAccount("+22370100011", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.approve(account.id());

        assertThatThrownBy(() -> reviewService.suspend(account.id(), " ")).isInstanceOf(IllegalArgumentException.class);
        assertThat(reviewService.detail(account.id()).summary().status()).isEqualTo(DriverAccountStatus.APPROVED);
    }
}
