package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.application.PasswordReconfirmation;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.AccountLockedException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.vendormanagement.domain.AllLocations;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.VendorStaffRegistrationPending;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.vendormanagement.domain.BusinessRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.web.multipart.MultipartFile;

import java.time.Duration;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class VendorManagementIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired
    BusinessAdminService businessAdminService;

    @Autowired
    LocationService locationService;

    @Autowired
    VendorStaffService vendorStaffService;

    @Autowired
    BusinessProfileService businessProfileService;

    @Autowired
    VendorStaffAuthenticationService vendorStaffAuthenticationService;

    @Autowired
    VendorRegistrationService vendorRegistrationService;

    @Autowired
    CategoryQueryService categoryQueryService;

    @Autowired
    BusinessRepository businessRepository;

    @Autowired
    VendorApplicationReviewService reviewService;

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
        AdminActorContext.clear();
    }

    private void actAs(VendorStaffRole role) {
        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), role));
    }

    @Test
    void aLocationCreatedUnderOneBusinessIsInvisibleToAnotherBusinessesContext() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        var otherBusinessId = TenantId.generate();

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var location = locationService.create(business.id(), "Downtown", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6392, -8.0029), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)));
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
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var location = locationService.create(business.id(), "Downtown", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6392, -8.0029), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)));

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
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        vendorStaffService.create(business.id(), PhoneNumber.of("+22370000040"), VendorStaffRole.OWNER, new AllLocations());

        assertThatThrownBy(() -> vendorStaffService.create(
                business.id(), PhoneNumber.of("+22370000041"), VendorStaffRole.OWNER, new AllLocations()))
            .isInstanceOf(DomainException.class);
        TenantContext.clear();
    }

    @Test
    void invitingAStaffMemberWithOwnerRoleIsRejected() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        assertThatThrownBy(() -> vendorStaffService.inviteStaff(
                business.id(), PhoneNumber.of("+22370000042"), "Temp#1234", VendorStaffRole.OWNER, new AllLocations()))
            .isInstanceOf(DomainException.class);
        TenantContext.clear();
    }

    @Test
    void invitedManagersAndStaffAppearInTheBusinessListing() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        vendorStaffService.inviteStaff(business.id(), PhoneNumber.of("+22370000043"), "Temp#1234", VendorStaffRole.MANAGER, new AllLocations());
        vendorStaffService.inviteStaff(business.id(), PhoneNumber.of("+22370000044"), "Temp#1234", VendorStaffRole.STAFF, new AllLocations());

        var staff = vendorStaffService.listForBusiness(business.id());
        TenantContext.clear();

        assertThat(staff).extracting(a -> a.phoneNumber().value())
            .containsExactlyInAnyOrder("+22370000043", "+22370000044");
    }

    @Test
    void createdLocationsAppearInTheBusinessListing() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        locationService.create(business.id(), "Downtown", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6392, -8.0029), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)));
        locationService.create(business.id(), "Airport Road", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.5340, -7.9497), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)));

        var locations = locationService.listForBusiness(business.id());
        TenantContext.clear();

        assertThat(locations).extracting(l -> l.name()).containsExactlyInAnyOrder("Downtown", "Airport Road");
    }

    @Test
    void anOwnerRegisteringViaPhoneThenSubmittingRegistrationCreatesAPendingReviewBusiness() {
        var phone = PhoneNumber.of("+22370000060");
        vendorStaffAuthenticationService.requestPhoneOtp(phone, null);
        var result = vendorStaffAuthenticationService.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22370000060"), SessionSlot.MAIN);

        assertThat(result).isInstanceOf(VendorStaffRegistrationPending.class);
        var staffAccountId = ((VendorStaffRegistrationPending) result).staffAccountId();

        var primaryCategoryId = categoryQueryService.activeTopLevel().get(0).id();
        var additionalCategoryId = categoryQueryService.activeTopLevel().get(1).id();

        var registrationResult = vendorRegistrationService.submitRegistration(
            staffAccountId, "Secret-Pass-1", "Naddina SARL", "Naddina Grill", phone, BUSINESS_EMAIL, BusinessType.RESTAURANT,
            new MockMultipartFile("certificate", "certificate.pdf", "application/pdf", "certificate-bytes".getBytes()),
            "Ibrahim Traore", IdDocumentType.PASSPORT,
            new MockMultipartFile("idFront", "id-front.jpg", "image/jpeg", "front-bytes".getBytes()),
            new MockMultipartFile("idBack", "id-back.jpg", "image/jpeg", "back-bytes".getBytes()),
            new MockMultipartFile("logo", "logo.png", "image/png", "logo-bytes".getBytes()),
            primaryCategoryId, List.of(additionalCategoryId, primaryCategoryId), List.of("Malian cuisine", "Street food"), SessionSlot.MAIN);
        var business = registrationResult.business();

        assertThat(business.status()).isEqualTo(BusinessStatus.PENDING_REVIEW);
        assertThat(business.certificateDocumentUrl()).isNotNull();
        assertThat(business.ownerStaffAccountId()).isEqualTo(staffAccountId);
        assertThat(business.logoUrl()).isNotNull();
        assertThat(businessRepository.findCategoryIds(business.id())).containsExactly(primaryCategoryId, additionalCategoryId);
        assertThat(vendorStaffAuthenticationService.loginWithPassword(phone, "Secret-Pass-1", SessionSlot.MAIN)).isInstanceOf(com.amansi.vendormanagement.domain.VendorStaffAuthenticated.class);
        assertThat(registrationResult.tokenPair().accessToken()).isNotBlank();
        assertThat(registrationResult.tokenPair().refreshToken()).isNotBlank();
    }

    @Test
    void registrationRejectsAPrimaryCategoryThatIsNotAnActivePlatformCategory() {
        var phone = PhoneNumber.of("+22370000061");
        vendorStaffAuthenticationService.requestPhoneOtp(phone, null);
        var result = vendorStaffAuthenticationService.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22370000061"), SessionSlot.MAIN);
        var staffAccountId = ((VendorStaffRegistrationPending) result).staffAccountId();

        assertThatThrownBy(() -> vendorRegistrationService.submitRegistration(
                staffAccountId, "Secret-Pass-1", "Naddina SARL", "Naddina Grill", PhoneNumber.of("+22370009061"), BUSINESS_EMAIL,
                BusinessType.RESTAURANT,
                new MockMultipartFile("certificate", "certificate.pdf", "application/pdf", "certificate-bytes".getBytes()),
                "Ibrahim Traore", IdDocumentType.PASSPORT,
                new MockMultipartFile("idFront", "id-front.jpg", "image/jpeg", "front-bytes".getBytes()),
                new MockMultipartFile("idBack", "id-back.jpg", "image/jpeg", "back-bytes".getBytes()),
                null, UUID.randomUUID(), List.of(), List.of(), SessionSlot.MAIN))
            .isInstanceOf(com.amansi.platform.api.ResourceNotFoundException.class);
    }

    @Test
    void staffCannotInviteOtherStaff() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.STAFF);
        assertThatThrownBy(() -> vendorStaffService.inviteStaff(
                business.id(), PhoneNumber.of("+22370000045"), "Temp#1234", VendorStaffRole.STAFF, new AllLocations()))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void managerCanInviteStaffButOnlyOwnerCanChangeRoles() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.MANAGER);
        var invited = vendorStaffService.inviteStaff(
            business.id(), PhoneNumber.of("+22370000046"), "Temp#1234", VendorStaffRole.STAFF, new AllLocations());

        assertThatThrownBy(() -> vendorStaffService.changeRole(invited.id(), VendorStaffRole.MANAGER))
            .isInstanceOf(AuthorizationDeniedException.class);

        actAs(VendorStaffRole.OWNER);
        vendorStaffService.changeRole(invited.id(), VendorStaffRole.MANAGER);
    }

    @Test
    void staffCannotCreateALocation() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.STAFF);
        assertThatThrownBy(() -> locationService.create(business.id(), "Downtown", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6392, -8.0029), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0))))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aRoleCheckedOperationWithNoAuthenticatedVendorStaffContextIsDenied() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        assertThatThrownBy(() -> locationService.create(business.id(), "Downtown", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6392, -8.0029), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0))))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aLinkedStaffAccountCanReadItsOwnProfileAndBusinessStatus() {
        var business = businessAdminService.registerPendingReview("Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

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

    @Test
    void anAdminWithTheRightPermissionsReviewsAndApprovesAPendingApplication() {
        var business = businessAdminService.registerPendingReview("Review SARL", "Review Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.COFFEE_SHOP);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ, Permission.BUSINESS_APPROVE)));

        var listed = reviewService.list(false);
        assertThat(listed).anyMatch(item -> item.id().equals(business.id().value()));
        assertThat(reviewService.detail(business.id().value()).summary().status()).isEqualTo(BusinessStatus.PENDING_REVIEW);

        reviewService.approve(business.id().value());

        assertThat(reviewService.detail(business.id().value()).summary().status()).isEqualTo(BusinessStatus.ACTIVE);
    }

    @Test
    void anAdminReviewSeesTheLocationAddressAndOpeningHours() {
        var business = businessAdminService.registerPendingReview("Hours SARL", "Hours Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        locationService.create(business.id(), "Main", "Rue 12, Hamdallaye", "Bamako", "District de Bamako",
            GeoPoint.of(12.6392, -8.0029),
            new OpeningHours(List.of(new com.amansi.vendormanagement.domain.DaySchedule(
                java.time.DayOfWeek.MONDAY, java.time.LocalTime.of(9, 0), java.time.LocalTime.of(21, 30)))));
        TenantContext.clear();
        VendorStaffActorContext.clear();
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ)));

        var detail = reviewService.detail(business.id().value());

        assertThat(detail.locations()).hasSize(1);
        var location = detail.locations().get(0);
        assertThat(location.address()).isEqualTo("Rue 12, Hamdallaye");
        assertThat(location.province()).isEqualTo("District de Bamako");
        assertThat(location.openingHours()).hasSize(1);
        assertThat(location.openingHours().get(0).closesAt()).isEqualTo(java.time.LocalTime.of(21, 30));
    }

    @Test
    void anAdminRejectsAPendingApplicationWithAReasonTheVendorCanSee() {
        var business = businessAdminService.registerPendingReview("Reject SARL", "Reject Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ, Permission.BUSINESS_REJECT)));

        reviewService.reject(business.id().value(), "The certificate is expired.");

        var summary = reviewService.detail(business.id().value()).summary();
        assertThat(summary.status()).isEqualTo(BusinessStatus.REJECTED);
        assertThat(summary.rejectionReason()).isEqualTo("The certificate is expired.");

        TenantContext.set(business.id());
        var seenByVendor = businessAdminService.getCurrentBusiness();
        assertThat(seenByVendor.status()).isEqualTo(BusinessStatus.REJECTED);
        assertThat(seenByVendor.rejectionReason()).isEqualTo("The certificate is expired.");
    }

    @Test
    void rejectingWithoutAReasonOrPermissionIsRefused() {
        var business = businessAdminService.registerPendingReview("Blank SARL", "Blank Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_REJECT)));

        assertThatThrownBy(() -> reviewService.reject(business.id().value(), " ")).isInstanceOf(IllegalArgumentException.class);

        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ)));
        assertThatThrownBy(() -> reviewService.reject(business.id().value(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void anOvernightLocationScheduleIsStoredAndSurfacedToTheAdmin() {
        var business = businessAdminService.registerPendingReview("Night SARL", "Night Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.FOOD_TRUCK);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        locationService.create(business.id(), "Truck", "Rue 1", "Bamako", "District de Bamako",
            GeoPoint.of(12.6392, -8.0029),
            new OpeningHours(List.of(new com.amansi.vendormanagement.domain.DaySchedule(
                java.time.DayOfWeek.FRIDAY, java.time.LocalTime.of(18, 0), java.time.LocalTime.of(2, 0)))));
        TenantContext.clear();
        VendorStaffActorContext.clear();
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ)));

        var hours = reviewService.detail(business.id().value()).locations().get(0).openingHours().get(0);

        assertThat(hours.opensAt()).isEqualTo(java.time.LocalTime.of(18, 0));
        assertThat(hours.closesAt()).isEqualTo(java.time.LocalTime.of(2, 0));
    }

    @Test
    void anAdminSuspendsWithAReasonAndReactivationClearsIt() {
        var business = businessAdminService.registerPendingReview("Susp SARL", "Susp Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(
            Permission.BUSINESS_READ, Permission.BUSINESS_APPROVE, Permission.BUSINESS_SUSPEND, Permission.BUSINESS_REACTIVATE)));
        reviewService.approve(business.id().value());

        assertThatThrownBy(() -> reviewService.suspend(business.id().value(), " ")).isInstanceOf(IllegalArgumentException.class);
        reviewService.suspend(business.id().value(), "Repeated customer complaints.");

        var suspended = reviewService.detail(business.id().value()).summary();
        assertThat(suspended.status()).isEqualTo(BusinessStatus.SUSPENDED);
        assertThat(suspended.statusReason()).isEqualTo("Repeated customer complaints.");

        reviewService.reactivate(business.id().value());
        assertThat(reviewService.detail(business.id().value()).summary().statusReason()).isNull();
    }

    @Test
    void deletingAVendorHidesItFromTheDefaultListButKeepsItsData() {
        var business = businessAdminService.registerPendingReview("Gone SARL", "Gone Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ, Permission.BUSINESS_DELETE)));

        assertThatThrownBy(() -> reviewService.delete(business.id().value(), "")).isInstanceOf(IllegalArgumentException.class);
        reviewService.delete(business.id().value(), "Fraudulent registration.");

        assertThat(reviewService.list(false)).noneMatch(item -> item.id().equals(business.id().value()));
        assertThat(reviewService.list(true)).anyMatch(item -> item.id().equals(business.id().value()) && item.status() == BusinessStatus.DELETED);
        assertThat(reviewService.detail(business.id().value()).summary().statusReason()).isEqualTo("Fraudulent registration.");
        assertThatThrownBy(() -> reviewService.delete(business.id().value(), "Again")).isInstanceOf(DomainException.class);
    }

    @Test
    void suspendDeactivateAndDeleteEachRequireTheirOwnPermission() {
        var business = businessAdminService.registerPendingReview("Perm SARL", "Perm Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ)));

        assertThatThrownBy(() -> reviewService.suspend(business.id().value(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> reviewService.deactivate(business.id().value(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> reviewService.delete(business.id().value(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aDeletedBusinessesStaffCanNoLongerSignInOrRefreshButASuspendedOnesStillCan() {
        var business = businessAdminService.registerPendingReview("Del SARL", "Del Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var phone = PhoneNumber.of("+22370000401");
        var staff = vendorStaffService.inviteStaff(business.id(), phone, "Temp#1234", VendorStaffRole.STAFF, new AllLocations());
        TenantContext.clear();
        VendorStaffActorContext.clear();
        var authenticated = (com.amansi.vendormanagement.domain.VendorStaffAuthenticated) vendorStaffAuthenticationService.loginWithPassword(phone, "Temp#1234", SessionSlot.MAIN);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(
            Permission.BUSINESS_APPROVE, Permission.BUSINESS_SUSPEND, Permission.BUSINESS_DELETE)));
        reviewService.approve(business.id().value());
        reviewService.suspend(business.id().value(), "Under investigation.");

        var stillSignedIn = vendorStaffAuthenticationService.loginWithPassword(phone, "Temp#1234", SessionSlot.MAIN);
        assertThat(stillSignedIn).isInstanceOf(com.amansi.vendormanagement.domain.VendorStaffAuthenticated.class);

        reviewService.delete(business.id().value(), "Removed from the platform.");

        assertThatThrownBy(() -> vendorStaffAuthenticationService.loginWithPassword(phone, "Temp#1234", SessionSlot.MAIN))
            .isInstanceOf(AccountLockedException.class);
        var currentRefreshToken = ((com.amansi.vendormanagement.domain.VendorStaffAuthenticated) stillSignedIn).tokenPair().refreshToken();
        assertThatThrownBy(() -> vendorStaffAuthenticationService.refresh(currentRefreshToken))
            .isInstanceOf(AccountLockedException.class);
        assertThat(authenticated).isNotNull();
        assertThat(staff.id()).isNotNull();
    }

    @Test
    void reviewActionsRequireTheMatchingPermission() {
        var business = businessAdminService.registerPendingReview("Denied SARL", "Denied Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ)));

        assertThatThrownBy(() -> reviewService.approve(business.id().value())).isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void approvingAnAlreadyActiveBusinessIsAClientError() {
        var business = businessAdminService.registerPendingReview("Twice SARL", "Twice Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.FAST_FOOD);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_APPROVE)));
        reviewService.approve(business.id().value());

        assertThatThrownBy(() -> reviewService.approve(business.id().value())).isInstanceOf(DomainException.class);
    }

    @Test
    void anInvitedStaffMemberSignsInWithPhoneAndPasswordAndMustChooseTheirOwnPassword() {
        var business = businessAdminService.registerPendingReview("Login SARL", "Login Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var phone = PhoneNumber.of("+22370000101");
        var invited = vendorStaffService.inviteStaff(business.id(), phone, "Temp#1234", VendorStaffRole.STAFF, new AllLocations());
        TenantContext.clear();

        assertThat(vendorStaffAuthenticationService.loginWithPassword(phone, "Temp#1234", SessionSlot.MAIN))
            .isInstanceOf(com.amansi.vendormanagement.domain.VendorStaffAuthenticated.class);

        TenantContext.set(business.id());
        AuthenticatedActorContext.set(new AuthenticatedToken(invited.id(), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS));
        assertThat(vendorStaffService.getCurrentStaffAccount().mustChangePassword()).isTrue();

        assertThatThrownBy(() -> vendorStaffService.changeOwnPassword("wrong-password", "Better#5678"))
            .isInstanceOfSatisfying(DomainException.class, failure ->
                assertThat(failure.code()).isEqualTo(PasswordReconfirmation.FAILURE_CODE));
        assertThatThrownBy(() -> vendorStaffService.changeOwnPassword("Temp#1234", "short"))
            .isInstanceOf(IllegalArgumentException.class);

        vendorStaffService.changeOwnPassword("Temp#1234", "Better#5678");

        assertThat(vendorStaffService.getCurrentStaffAccount().mustChangePassword()).isFalse();
        TenantContext.clear();
        assertThat(vendorStaffAuthenticationService.loginWithPassword(phone, "Better#5678", SessionSlot.MAIN))
            .isInstanceOf(com.amansi.vendormanagement.domain.VendorStaffAuthenticated.class);
        assertThatThrownBy(() -> vendorStaffAuthenticationService.loginWithPassword(phone, "Temp#1234", SessionSlot.MAIN))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void aPhoneNumberAlreadyInUseCannotBeInvitedAgain() {
        var business = businessAdminService.registerPendingReview("Dup SARL", "Dup Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var phone = PhoneNumber.of("+22370000102");
        vendorStaffService.inviteStaff(business.id(), phone, "Temp#1234", VendorStaffRole.STAFF, new AllLocations());

        assertThatThrownBy(() -> vendorStaffService.inviteStaff(business.id(), phone, "Temp#1234", VendorStaffRole.STAFF, new AllLocations()))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void anOwnerResetsAStaffPasswordAndNobodyResetsTheirOwnOrTheOwnersThisWay() {
        var business = businessAdminService.registerPendingReview("Reset SARL", "Reset Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var owner = vendorStaffService.create(business.id(), PhoneNumber.of("+22370000103"), VendorStaffRole.OWNER, new AllLocations());
        var phone = PhoneNumber.of("+22370000104");
        var invited = vendorStaffService.inviteStaff(business.id(), phone, "Temp#1234", VendorStaffRole.STAFF, new AllLocations());
        var manager = vendorStaffService.inviteStaff(business.id(), PhoneNumber.of("+22370000105"), "Temp#1234", VendorStaffRole.MANAGER, new AllLocations());

        VendorStaffActorContext.set(new ResolvedVendorStaffActor(owner.id(), VendorStaffRole.OWNER));
        vendorStaffService.resetPassword(invited.id(), "Reset#98765");
        assertThatThrownBy(() -> vendorStaffService.resetPassword(owner.id(), "Reset#98765")).isInstanceOf(DomainException.class);

        VendorStaffActorContext.set(new ResolvedVendorStaffActor(manager.id(), VendorStaffRole.MANAGER));
        assertThatThrownBy(() -> vendorStaffService.resetPassword(owner.id(), "Reset#98765")).isInstanceOf(DomainException.class);

        TenantContext.clear();
        assertThat(vendorStaffAuthenticationService.loginWithPassword(phone, "Reset#98765", SessionSlot.MAIN))
            .isInstanceOf(com.amansi.vendormanagement.domain.VendorStaffAuthenticated.class);
        assertThatThrownBy(() -> vendorStaffAuthenticationService.loginWithPassword(phone, "Temp#1234", SessionSlot.MAIN))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void removingAStaffMemberHidesThemBlocksSignInAndFreesThePhoneNumber() {
        var business = businessAdminService.registerPendingReview("Remove SARL", "Remove Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var owner = vendorStaffService.create(business.id(), PhoneNumber.of("+22370000106"), VendorStaffRole.OWNER, new AllLocations());
        var phone = PhoneNumber.of("+22370000107");
        var invited = vendorStaffService.inviteStaff(business.id(), phone, "Temp#1234", VendorStaffRole.STAFF, new AllLocations());

        VendorStaffActorContext.set(new ResolvedVendorStaffActor(owner.id(), VendorStaffRole.OWNER));
        assertThatThrownBy(() -> vendorStaffService.remove(owner.id())).isInstanceOf(DomainException.class);

        vendorStaffService.remove(invited.id());

        assertThat(vendorStaffService.listForBusiness(business.id())).extracting(account -> account.id()).containsExactly(owner.id());
        assertThatThrownBy(() -> vendorStaffService.reactivate(invited.id())).isInstanceOf(ResourceNotFoundException.class);
        TenantContext.clear();
        assertThatThrownBy(() -> vendorStaffAuthenticationService.loginWithPassword(phone, "Temp#1234", SessionSlot.MAIN))
            .isInstanceOf(InvalidCredentialsException.class);

        TenantContext.set(business.id());
        var replacement = vendorStaffService.inviteStaff(business.id(), phone, "Fresh#123456", VendorStaffRole.STAFF, new AllLocations());
        assertThat(replacement.id()).isNotEqualTo(invited.id());
        TenantContext.clear();
        assertThat(vendorStaffAuthenticationService.loginWithPassword(phone, "Fresh#123456", SessionSlot.MAIN))
            .isInstanceOf(com.amansi.vendormanagement.domain.VendorStaffAuthenticated.class);
    }

    @Test
    void aDeactivatedStaffMemberCanNoLongerRefreshTheirSession() {
        var business = businessAdminService.registerPendingReview("Refresh SARL", "Refresh Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var phone = PhoneNumber.of("+22370000108");
        var invited = vendorStaffService.inviteStaff(business.id(), phone, "Temp#1234", VendorStaffRole.STAFF, new AllLocations());
        TenantContext.clear();
        var authenticated = (com.amansi.vendormanagement.domain.VendorStaffAuthenticated)
            vendorStaffAuthenticationService.loginWithPassword(phone, "Temp#1234", SessionSlot.MAIN);

        TenantContext.set(business.id());
        vendorStaffService.deactivate(invited.id());
        TenantContext.clear();

        assertThatThrownBy(() -> vendorStaffAuthenticationService.refresh(authenticated.tokenPair().refreshToken()))
            .isInstanceOf(AccountLockedException.class);
    }

    @TestConfiguration
    static class FakeDocumentStorageConfig {
        @Bean
        @Primary
        DocumentStorageService documentStorageService() {
            return new DocumentStorageService() {
                @Override
                public String upload(UUID ownerId, String docType, MultipartFile file) {
                    return "in-memory://%s/%s".formatted(docType, ownerId);
                }

                @Override
                public String uploadSensitive(UUID ownerId, String docType, MultipartFile file) {
                    return "in-memory://%s/%s".formatted(docType, ownerId);
                }

                @Override
                public String signedUrlFor(String storedReference, Duration ttl) {
                    return storedReference;
                }
            };
        }
    }

    @Test
    void anOwnerUpdatesTheProfileWithoutTouchingAnotherBusiness() {
        var business = businessAdminService.registerPendingReview("Profile SARL", "Profile Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        var other = businessAdminService.registerPendingReview("Other SARL", "Other Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);

        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var updated = businessProfileService.updateProfile("Profile Kitchen", "Grills.", PhoneNumber.of("+22370000061"), Email.of("kitchen@amansi.ml"));

        assertThat(updated.displayName()).isEqualTo("Profile Kitchen");
        assertThat(businessAdminService.getCurrentBusiness().description()).isEqualTo("Grills.");
        assertThat(businessAdminService.getCurrentBusiness().legalName()).isEqualTo("Profile SARL");
        TenantContext.set(other.id());
        assertThat(businessAdminService.getCurrentBusiness().displayName()).isEqualTo("Other Grill");
    }

    private static MockMultipartFile image(String name, String contentType) {
        return new MockMultipartFile(name, name + ".jpg", contentType, new byte[] {1, 2, 3});
    }

    @Test
    void anOwnerUploadsReplacesAndRemovesTheCoverImageOfItsOwnBusinessOnly() {
        var business = businessAdminService.registerPendingReview("Cover SARL", "Cover Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        var other = businessAdminService.registerPendingReview("Plain SARL", "Plain Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);

        var uploaded = businessProfileService.replaceCoverImage(image("coverImage", "image/jpeg"));
        assertThat(uploaded.coverImageUrl()).isEqualTo("in-memory://BUSINESS_COVER_IMAGE/" + business.id().value());
        assertThat(businessAdminService.getCurrentBusiness().coverImageUrl()).isNotNull();

        var replaced = businessProfileService.replaceCoverImage(image("coverImage", "image/webp"));
        assertThat(replaced.coverImageUrl()).isNotNull();

        var removed = businessProfileService.removeCoverImage();
        assertThat(removed.coverImageUrl()).isNull();
        assertThat(businessAdminService.getCurrentBusiness().coverImageUrl()).isNull();

        businessProfileService.replaceCoverImage(image("coverImage", "image/png"));
        TenantContext.set(other.id());
        assertThat(businessAdminService.getCurrentBusiness().coverImageUrl()).isNull();
    }

    @Test
    void theCoverImageMustBeAJpgPngOrWebpImage() {
        var business = businessAdminService.registerPendingReview("Bad Cover SARL", "Bad Cover", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);

        assertThatThrownBy(() -> businessProfileService.replaceCoverImage(image("coverImage", "application/pdf")))
            .isInstanceOf(DomainException.class)
            .hasMessageContaining("cover image");
        assertThatThrownBy(() -> businessProfileService.replaceCoverImage(new MockMultipartFile("coverImage", new byte[0])))
            .isInstanceOf(DomainException.class);
        assertThat(businessAdminService.getCurrentBusiness().coverImageUrl()).isNull();
    }

    @Test
    void aStaffMemberCannotChangeTheCoverImage() {
        var business = businessAdminService.registerPendingReview("Denied Cover SARL", "Denied Cover", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.STAFF);

        assertThatThrownBy(() -> businessProfileService.replaceCoverImage(image("coverImage", "image/jpeg")))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> businessProfileService.removeCoverImage())
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aManagerSetsTheBookingCapacityOfALocationAndOnlyThatOne() {
        var business = businessAdminService.registerPendingReview("Seats SARL", "Seats Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.MANAGER);
        var hours = OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0));
        var first = locationService.create(business.id(), "Main", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6, -8.0), hours);
        var second = locationService.create(business.id(), "Annex", "Rue 2", "Bamako", "Bamako", GeoPoint.of(12.7, -8.0), hours);
        assertThat(first.bookingCapacityPerSlot()).isZero();

        var changed = locationService.changeBookingCapacity(first.id(), 30);

        assertThat(changed.bookingCapacityPerSlot()).isEqualTo(30);
        var stored = locationService.listForBusiness(business.id());
        assertThat(stored).filteredOn(location -> location.id().equals(first.id()))
            .singleElement().satisfies(location -> assertThat(location.bookingCapacityPerSlot()).isEqualTo(30));
        assertThat(stored).filteredOn(location -> location.id().equals(second.id()))
            .singleElement().satisfies(location -> assertThat(location.bookingCapacityPerSlot()).isZero());
    }

    @Test
    void aStaffMemberCannotChangeTheBookingCapacity() {
        var business = businessAdminService.registerPendingReview("Denied Seats SARL", "Denied Seats", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var location = locationService.create(business.id(), "Main", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6, -8.0), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)));
        actAs(VendorStaffRole.STAFF);

        assertThatThrownBy(() -> locationService.changeBookingCapacity(location.id(), 30))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void theBookingCapacityMustStayWithinTheLimits() {
        var business = businessAdminService.registerPendingReview("Limit SARL", "Limit Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var location = locationService.create(business.id(), "Main", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6, -8.0), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)));

        assertThatThrownBy(() -> locationService.changeBookingCapacity(location.id(), -1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> locationService.changeBookingCapacity(location.id(), 501)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aStaffMemberCannotUpdateTheProfileOrLocations() {
        var business = businessAdminService.registerPendingReview("Denied Profile SARL", "Denied Profile", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.STAFF);

        assertThatThrownBy(() -> businessProfileService.updateProfile("X", null, BUSINESS_PHONE, BUSINESS_EMAIL))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> locationService.create(business.id(), "Main", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6, -8.0), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0))))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThat(locationService.listForBusiness(business.id())).isEmpty();
    }

    @Test
    void aManagerUpdatesLocationDetailsAndOvernightOpeningHours() {
        var business = businessAdminService.registerPendingReview("Edit SARL", "Edit Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var location = locationService.create(business.id(), "Main", "Rue 1", "Bamako", "Bamako", GeoPoint.of(12.6392, -8.0029), OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)));

        actAs(VendorStaffRole.MANAGER);
        locationService.updateDetails(location.id(), "Main Street", "Rue 2", "Kayes", "Kayes", GeoPoint.of(14.4469, -11.4445));
        locationService.changeOpeningHours(location.id(), new OpeningHours(List.of(
            new com.amansi.vendormanagement.domain.DaySchedule(java.time.DayOfWeek.SATURDAY, java.time.LocalTime.of(18, 0), java.time.LocalTime.of(2, 0)))));

        var reloaded = locationService.listForBusiness(business.id()).get(0);
        assertThat(reloaded.name()).isEqualTo("Main Street");
        assertThat(reloaded.city()).isEqualTo("Kayes");
        assertThat(reloaded.openingHours().days()).hasSize(1);
        assertThat(reloaded.openingHours().days().get(0).closesNextDay()).isTrue();
    }

    @Test
    void managersMayOnlyInviteAndManageStaffMembersAndOnlyOwnersAssignRoles() {
        var business = businessAdminService.registerPendingReview("Team SARL", "Team Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.MANAGER);

        var invited = vendorStaffService.inviteStaff(business.id(), PhoneNumber.of("+22370000071"), "Temp#1234", VendorStaffRole.STAFF, new AllLocations());
        assertThat(invited.role()).isEqualTo(VendorStaffRole.STAFF);
        assertThatThrownBy(() -> vendorStaffService.inviteStaff(business.id(), PhoneNumber.of("+22370000072"), "Temp#1234", VendorStaffRole.MANAGER, new AllLocations()))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> vendorStaffService.changeRole(invited.id(), VendorStaffRole.MANAGER))
            .isInstanceOf(AuthorizationDeniedException.class);

        actAs(VendorStaffRole.OWNER);
        vendorStaffService.changeRole(invited.id(), VendorStaffRole.MANAGER);
        assertThat(vendorStaffService.listForBusiness(business.id())).extracting(account -> account.role())
            .containsExactly(VendorStaffRole.MANAGER);
        assertThatThrownBy(() -> vendorStaffService.changeRole(invited.id(), VendorStaffRole.OWNER))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void aDeactivatedStaffMemberCannotSignInAndCanBeReactivated() {
        var business = businessAdminService.registerPendingReview("Off SARL", "Off Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.MANAGER);
        var phone = PhoneNumber.of("+22370000081");
        var invited = vendorStaffService.inviteStaff(business.id(), phone, "Temp#1234", VendorStaffRole.STAFF, new AllLocations());

        vendorStaffService.deactivate(invited.id());
        TenantContext.clear();
        vendorStaffAuthenticationService.requestPhoneOtp(phone, null);
        assertThatThrownBy(() -> vendorStaffAuthenticationService.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22370000081"), SessionSlot.MAIN))
            .isInstanceOf(AccountLockedException.class);

        TenantContext.set(business.id());
        vendorStaffService.reactivate(invited.id());
        TenantContext.clear();
        vendorStaffAuthenticationService.requestPhoneOtp(phone, null);
        assertThat(vendorStaffAuthenticationService.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22370000081"), SessionSlot.MAIN))
            .isInstanceOf(com.amansi.vendormanagement.domain.VendorStaffAuthenticated.class);
    }

    @Test
    void anActorCannotDeactivateItselfOrAnOwnerAndAManagerCannotDeactivateAManager() {
        var business = businessAdminService.registerPendingReview("Self SARL", "Self Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        var owner = vendorStaffService.create(business.id(), PhoneNumber.of("+22370000091"), VendorStaffRole.OWNER, new AllLocations());
        var manager = vendorStaffService.create(business.id(), PhoneNumber.of("+22370000092"), VendorStaffRole.MANAGER, new AllLocations());
        var otherManager = vendorStaffService.create(business.id(), PhoneNumber.of("+22370000093"), VendorStaffRole.MANAGER, new AllLocations());

        VendorStaffActorContext.set(new ResolvedVendorStaffActor(manager.id(), VendorStaffRole.MANAGER));
        assertThatThrownBy(() -> vendorStaffService.deactivate(manager.id())).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> vendorStaffService.deactivate(otherManager.id())).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> vendorStaffService.deactivate(owner.id())).isInstanceOf(AuthorizationDeniedException.class);

        actAs(VendorStaffRole.OWNER);
        assertThatThrownBy(() -> vendorStaffService.deactivate(owner.id())).isInstanceOf(DomainException.class);
    }

    @Test
    void theStaffListOfOneBusinessIsInvisibleToAnother() {
        var business = businessAdminService.registerPendingReview("Iso SARL", "Iso Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT);
        var otherBusinessId = TenantId.generate();
        TenantContext.set(business.id());
        actAs(VendorStaffRole.OWNER);
        vendorStaffService.inviteStaff(business.id(), PhoneNumber.of("+22370000095"), "Temp#1234", VendorStaffRole.STAFF, new AllLocations());

        TenantContext.set(otherBusinessId);
        assertThat(vendorStaffService.listForBusiness(otherBusinessId)).isEmpty();
    }
}
