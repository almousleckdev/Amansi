package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverStatusPending;
import com.amansi.platform.api.ConflictException;
import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.application.DriverAuthenticationService;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverApplicantDetails;
import com.amansi.driveridentity.domain.DriverPersonalInfo;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.driveridentity.domain.Gender;
import com.amansi.driveridentity.domain.VehicleType;
import com.amansi.driveridentity.domain.WorkType;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.AuditLogFilter;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.time.Instant;
import java.time.LocalDate;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class DriverApplicationReviewIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired
    DriverApplicationReviewService reviewService;

    @Autowired
    DriverAuthenticationService authenticationService;

    @Autowired
    AuditLogService auditLogService;

    @Autowired
    DriverProfileService profileService;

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
            profile.describeApplicant(
                new DriverApplicantDetails(LocalDate.of(1995, 5, 20), WorkType.PART_TIME, Gender.FEMALE), LocalDate.now());
            profile.updateDetails("ID-" + phone, VehicleType.BICYCLE, "", "");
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
        assertThat(detail.applicant().dateOfBirth()).isEqualTo(LocalDate.of(1995, 5, 20));
        assertThat(detail.applicant().workType()).isEqualTo("PART_TIME");
        assertThat(detail.applicant().gender()).isEqualTo("FEMALE");
        assertThat(reviewService.list()).anyMatch(item -> item.id().equals(account.id()));
    }

    @Test
    void sensitiveDocumentsAreServedAsShortLivedSignedUrlsNotTheirStoredReference() {
        var account = accountRepository.save(DriverAccount.registerViaPhone(PhoneNumber.of("+22370100099"), Instant.now()));
        var profile = DriverProfile.startFor(account.id(), Instant.now());
        var storedReference = "cld-auth:image:jpg:amansi/driver/" + account.id() + "/NATIONAL_ID_FRONT_1";
        profile.attachDocument(DocumentType.NATIONAL_ID_FRONT, storedReference);
        profileRepository.save(profile);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);

        var signedUrl = reviewService.detail(account.id()).documents().nationalIdFrontUrl();

        assertThat(signedUrl).isNotEqualTo(storedReference);
        assertThat(signedUrl).startsWith("https://api.cloudinary.com/");
        assertThat(signedUrl).contains("expires_at=");
        assertThat(signedUrl).contains("signature=");
        assertThat(signedUrl).doesNotContain("cld-auth:");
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

    @Test
    void aRejectedDriverFixesTheApplicationResubmitsAndIsReviewedAgain() {
        var account = newAccount("+22370100050", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.reject(account.id(), "Please upload all the required documents, thank you");

        var rejected = profileService.viewOf(account.id());
        assertThat(rejected.status()).isEqualTo(DriverAccountStatus.REJECTED);
        assertThat(rejected.statusReason()).isEqualTo("Please upload all the required documents, thank you");
        assertThat(rejected.canResubmit()).isTrue();
        assertThat(rejected.submitted()).isFalse();
        assertThat(rejected.firstName()).isEqualTo("Aminata");
        assertThat(rejected.profilePhotoUrl()).isEqualTo("https://files/photo.jpg");

        profileService.updatePersonalInfo(
            account.id(), new DriverPersonalInfo("Aminata", "Traore", "District de Bamako", "Bamako"), null);
        profileService.submitProfile(account.id());

        var resubmitted = profileService.viewOf(account.id());
        assertThat(resubmitted.status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
        assertThat(resubmitted.statusReason()).isNull();
        assertThat(resubmitted.resubmissionCount()).isEqualTo(1);
        assertThat(resubmitted.lastName()).isEqualTo("Traore");
        var summary = reviewService.list().stream().filter(item -> item.id().equals(account.id())).findFirst().orElseThrow();
        assertThat(summary.status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
        assertThat(summary.resubmissionCount()).isEqualTo(1);
        assertThat(summary.submitted()).isTrue();

        reviewService.approve(account.id());
        assertThat(accountRepository.findById(account.id()).orElseThrow().status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void resubmittingIsRecordedInTheAuditLog() {
        var account = newAccount("+22370100051", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.reject(account.id(), "Blurry photo");
        profileService.submitProfile(account.id());

        actAsAdmin(Set.of(Permission.AUDIT_LOG_READ));
        var actions = auditLogService.search(
            new AuditLogFilter(null, null, "DriverAccount", AuditResult.SUCCESS, null, null), 0, 100).entries().stream()
            .map(view -> view.entry())
            .filter(entry -> account.id().toString().equals(entry.resourceId()))
            .map(entry -> entry.action())
            .toList();

        assertThat(actions).contains("DRIVER_REJECTED", "DRIVER_RESUBMITTED");
    }

    @Test
    void aFinalRejectionLeavesNoWayToEditOrResubmit() {
        var account = newAccount("+22370100052", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.reject(account.id(), "Fraudulent identity documents", false);

        var view = profileService.viewOf(account.id());
        assertThat(view.status()).isEqualTo(DriverAccountStatus.REJECTED);
        assertThat(view.canResubmit()).isFalse();
        assertThatThrownBy(() -> profileService.updatePersonalInfo(
            account.id(), new DriverPersonalInfo("A", "B", "Bamako", "Bamako"), null))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> profileService.submitProfile(account.id())).isInstanceOf(DomainException.class);
        assertThat(accountRepository.findById(account.id()).orElseThrow().status()).isEqualTo(DriverAccountStatus.REJECTED);
    }

    @Test
    void aDriverStillWaitingForReviewCannotEditTheApplication() {
        var account = newAccount("+22370100053", true);

        assertThatThrownBy(() -> profileService.updatePersonalInfo(
            account.id(), new DriverPersonalInfo("A", "B", "Bamako", "Bamako"), null))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void theLoginStatusTellsTheAppWhetherTheRejectedDriverMayResubmit() {
        var account = newAccount("+22370100054", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.reject(account.id(), "Photo is blurry");

        var status = authenticationService.statusOf(account.id());

        assertThat(status.status()).isEqualTo(DriverAccountStatus.REJECTED);
        assertThat(status.canResubmit()).isTrue();
    }

    private DriverAccount correctingApplicant(String phone, String nationalId, VehicleType vehicle, String plate) {
        var account = newAccount(phone, true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.reject(account.id(), "Please correct your numbers");
        profileService.updateDetails(account.id(), nationalId, vehicle, plate, "Red");
        return account;
    }

    @Test
    void aRiderWhoOnlyVerifiedAPhoneOrLeftTheFormUnfinishedIsNotShownToTheAdmin() {
        var phoneOnly = accountRepository.save(DriverAccount.registerViaPhone(PhoneNumber.of("+22370100060"), Instant.now()));
        var unfinished = newAccount("+22370100061", false);
        var correcting = newAccount("+22370100062", true);
        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        reviewService.reject(correcting.id(), "Photo is blurry");

        var shown = reviewService.list().stream().map(DriverApplicationSummary::id).toList();

        assertThat(shown).contains(correcting.id()).doesNotContain(phoneOnly.id(), unfinished.id());
    }

    @Test
    void submittingWithoutTheDocumentsIsRefusedAndStaysHidden() {
        var account = newAccount("+22370100063", false);

        assertThatThrownBy(() -> profileService.submitProfile(account.id()))
            .isInstanceOf(DomainException.class).hasMessageContaining("national ID front photo");

        actAsAdmin(ALL_DRIVER_PERMISSIONS);
        assertThat(reviewService.list()).noneMatch(item -> item.id().equals(account.id()));
    }

    @Test
    void aSecondRiderCannotApplyWithTheSameNationalIdNumberHoweverItIsWritten() {
        var first = newAccount("+22370100064", true);
        var second = correctingApplicant("+22370100065", "id 22370100064", VehicleType.BICYCLE, "");

        assertThatThrownBy(() -> profileService.submitProfile(second.id()))
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("DRIVER_NATIONAL_ID_TAKEN"));
        assertThat(accountRepository.findById(second.id()).orElseThrow().status()).isEqualTo(DriverAccountStatus.REJECTED);
        assertThat(profileService.viewOf(first.id()).submitted()).isTrue();
    }

    @Test
    void aSecondRiderCannotApplyWithTheSamePlateNumber() {
        var first = correctingApplicant("+22370100066", "PLATE-1", VehicleType.MOTORCYCLE, "AB-1234-MD");
        profileService.submitProfile(first.id());
        var second = correctingApplicant("+22370100067", "PLATE-2", VehicleType.MOTORCYCLE, "ab 1234 md");

        assertThatThrownBy(() -> profileService.submitProfile(second.id()))
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("DRIVER_PLATE_TAKEN"));
    }

    @Test
    void anUnfinishedApplicationDoesNotReserveItsNumbers() {
        var draft = newAccount("+22370100068", false);
        profileService.updateDetails(draft.id(), "DRAFT-9", VehicleType.MOTORCYCLE, "DR-9999", "Red");
        var owner = correctingApplicant("+22370100069", "DRAFT-9", VehicleType.MOTORCYCLE, "DR-9999");

        profileService.submitProfile(owner.id());

        assertThat(profileService.viewOf(owner.id()).submitted()).isTrue();
    }

    @Test
    void signingInTellsTheAppWhetherAnApplicationWasReallySent() {
        var unfinished = newAccount("+22370100070", false);
        var sent = newAccount("+22370100071", true);
        authenticationService.setPassword(unfinished.id(), "Secret-Pass-1");
        authenticationService.setPassword(sent.id(), "Secret-Pass-1");

        var notSent = authenticationService.loginWithPassword(PhoneNumber.of("+22370100070"), "Secret-Pass-1");
        var waiting = authenticationService.loginWithPassword(PhoneNumber.of("+22370100071"), "Secret-Pass-1");

        assertThat(((DriverStatusPending) notSent).onboardingCompleted()).isFalse();
        assertThat(((DriverStatusPending) waiting).onboardingCompleted()).isTrue();
    }
}
