package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.AllLocations;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.BusinessVertical;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.VendorStaffRegistrationPending;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class VendorManagementIntegrationTests {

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
    BusinessAdminService businessAdminService;

    @Autowired
    LocationService locationService;

    @Autowired
    VendorStaffService vendorStaffService;

    @Autowired
    VendorStaffAuthenticationService vendorStaffAuthenticationService;

    @Autowired
    VendorRegistrationService vendorRegistrationService;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    private static final PhoneNumber BUSINESS_PHONE = PhoneNumber.of("+22370000050");
    private static final Email BUSINESS_EMAIL = Email.of("owner@amansigrill.ml");

    private String currentOtpCode(String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:VENDOR_STAFF_PHONE_AUTH:%s".formatted(phone), "code");
    }

    @AfterEach
    void cleanUp() {
        TenantContext.clear();
        VendorStaffActorContext.clear();
        AuthenticatedActorContext.clear();
    }

    private void actAs(VendorStaffRole role) {
        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), role));
    }

    @Test
    void aLocationCreatedUnderOneBusinessIsInvisibleToAnotherBusinessesContext() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);
        var otherBusinessId = TenantId.generate();

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var location = locationService.create(business.id(), "Downtown", GeoPoint.of(12.6392, -8.0029), 5000);
        TenantContext.clear();
        VendorStaffActorContext.clear();

        TenantContext.set(business.id());
        assertThat(locationService.canAcceptOrders(location.id())).isFalse();
        TenantContext.clear();

        TenantContext.set(otherBusinessId);
        assertThatThrownBy(() -> locationService.canAcceptOrders(location.id()))
            .isInstanceOf(RuntimeException.class);
    }

    @Test
    void aLocationCannotOpenUntilItsBusinessIsApproved() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var location = locationService.create(business.id(), "Downtown", GeoPoint.of(12.6392, -8.0029), 5000);

        assertThatThrownBy(() -> locationService.open(location.id())).isInstanceOf(DomainException.class);
        TenantContext.clear();
        VendorStaffActorContext.clear();

        businessAdminService.approve(business.id());

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        locationService.open(location.id());
        assertThat(locationService.canAcceptOrders(location.id())).isTrue();
        TenantContext.clear();
        VendorStaffActorContext.clear();
    }

    @Test
    void aBusinessCanOnlyHaveOneOwner() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        vendorStaffService.create(business.id(), PhoneNumber.of("+22370000040"), VendorStaffRole.OWNER, new AllLocations());

        assertThatThrownBy(() -> vendorStaffService.create(
                business.id(), PhoneNumber.of("+22370000041"), VendorStaffRole.OWNER, new AllLocations()))
            .isInstanceOf(DomainException.class);
        TenantContext.clear();
    }

    @Test
    void invitingAStaffMemberWithOwnerRoleIsRejected() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        assertThatThrownBy(() -> vendorStaffService.inviteStaff(
                business.id(), PhoneNumber.of("+22370000042"), VendorStaffRole.OWNER, new AllLocations()))
            .isInstanceOf(DomainException.class);
        TenantContext.clear();
    }

    @Test
    void invitedManagersAndStaffAppearInTheBusinessListing() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        vendorStaffService.inviteStaff(business.id(), PhoneNumber.of("+22370000043"), VendorStaffRole.MANAGER, new AllLocations());
        vendorStaffService.inviteStaff(business.id(), PhoneNumber.of("+22370000044"), VendorStaffRole.STAFF, new AllLocations());

        var staff = vendorStaffService.listForBusiness(business.id());
        TenantContext.clear();

        assertThat(staff).extracting(a -> a.phoneNumber().value())
            .containsExactlyInAnyOrder("+22370000043", "+22370000044");
    }

    @Test
    void createdLocationsAppearInTheBusinessListing() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        locationService.create(business.id(), "Downtown", GeoPoint.of(12.6392, -8.0029), 5000);
        locationService.create(business.id(), "Airport Road", GeoPoint.of(12.5340, -7.9497), 3000);

        var locations = locationService.listForBusiness(business.id());
        TenantContext.clear();

        assertThat(locations).extracting(l -> l.name()).containsExactlyInAnyOrder("Downtown", "Airport Road");
    }

    @Test
    void anOwnerRegisteringViaPhoneThenSubmittingRegistrationCreatesAPendingReviewBusiness() {
        var phone = PhoneNumber.of("+22370000060");
        vendorStaffAuthenticationService.requestPhoneOtp(phone);
        var result = vendorStaffAuthenticationService.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22370000060"));

        assertThat(result).isInstanceOf(VendorStaffRegistrationPending.class);
        var staffAccountId = ((VendorStaffRegistrationPending) result).staffAccountId();

        var business = vendorRegistrationService.submitRegistration(
            staffAccountId, "Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT,
            new MockMultipartFile("certificate", "certificate.pdf", "application/pdf", "certificate-bytes".getBytes()),
            "Ibrahim Traore", IdDocumentType.PASSPORT,
            new MockMultipartFile("idFront", "id-front.jpg", "image/jpeg", "front-bytes".getBytes()),
            new MockMultipartFile("idBack", "id-back.jpg", "image/jpeg", "back-bytes".getBytes()),
            List.of("Malian cuisine", "Street food"));

        assertThat(business.status()).isEqualTo(BusinessStatus.PENDING_REVIEW);
        assertThat(business.certificateDocumentUrl()).isNotNull();
        assertThat(business.ownerStaffAccountId()).isEqualTo(staffAccountId);
    }

    @Test
    void staffCannotInviteOtherStaff() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.STAFF);
        assertThatThrownBy(() -> vendorStaffService.inviteStaff(
                business.id(), PhoneNumber.of("+22370000045"), VendorStaffRole.STAFF, new AllLocations()))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void managerCanInviteStaffButOnlyOwnerCanChangeRoles() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.MANAGER);
        var invited = vendorStaffService.inviteStaff(
            business.id(), PhoneNumber.of("+22370000046"), VendorStaffRole.STAFF, new AllLocations());

        assertThatThrownBy(() -> vendorStaffService.changeRole(invited.id(), VendorStaffRole.MANAGER))
            .isInstanceOf(AuthorizationDeniedException.class);

        actAs(VendorStaffRole.OWNER);
        vendorStaffService.changeRole(invited.id(), VendorStaffRole.MANAGER);
    }

    @Test
    void staffCannotCreateALocation() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.STAFF);
        assertThatThrownBy(() -> locationService.create(business.id(), "Downtown", GeoPoint.of(12.6392, -8.0029), 5000))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aRoleCheckedOperationWithNoAuthenticatedVendorStaffContextIsDenied() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        assertThatThrownBy(() -> locationService.create(business.id(), "Downtown", GeoPoint.of(12.6392, -8.0029), 5000))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aLinkedStaffAccountCanReadItsOwnProfileAndBusinessStatus() {
        var business = businessAdminService.registerPendingReview("Amansi SARL", "Amansi Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessVertical.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var owner = vendorStaffService.create(business.id(), PhoneNumber.of("+22370000047"), VendorStaffRole.OWNER, new AllLocations());
        AuthenticatedActorContext.set(new AuthenticatedToken(owner.id(), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS));

        var self = vendorStaffService.getCurrentStaffAccount();
        var currentBusiness = businessAdminService.getCurrentBusiness();

        assertThat(self.id()).isEqualTo(owner.id());
        assertThat(currentBusiness.id()).isEqualTo(business.id());
        assertThat(currentBusiness.status()).isEqualTo(BusinessStatus.PENDING_REVIEW);
    }

    @TestConfiguration
    static class FakeDocumentStorageConfig {
        @Bean
        @Primary
        DocumentStorageService documentStorageService() {
            return (ownerId, docType, file) -> "in-memory://%s/%s".formatted(docType, ownerId);
        }
    }
}
