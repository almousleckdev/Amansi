package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.AuditLogFilter;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.mock.web.MockMultipartFile;

import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@Import(InMemoryDocumentStorageConfiguration.class)
class VendorApplicationResubmissionIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired
    VendorRegistrationService registrationService;

    @Autowired
    VendorApplicationReviewService reviewService;

    @Autowired
    VendorApplicationResubmissionService resubmissionService;

    @Autowired
    VendorStaffAccountAuthRepository staffAccounts;

    @Autowired
    BusinessRepository businesses;

    @Autowired
    CategoryQueryService categories;

    @Autowired
    AuditLogService auditLogService;

    private static final java.util.concurrent.atomic.AtomicInteger PHONE_COUNTER = new java.util.concurrent.atomic.AtomicInteger(4000);

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private void actAsAdmin(Permission... permissions) {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(permissions)));
    }

    private MockMultipartFile file(String name) {
        return new MockMultipartFile(name, name + ".jpg", "image/jpeg", name.getBytes());
    }

    private UUID topLevelCategory(int index) {
        return categories.activeTopLevel().get(index).id();
    }

    private record Registered(UUID staffAccountId, UUID businessId) {
    }

    private Registered registerBusiness() {
        var phone = PhoneNumber.of("+2237090%04d".formatted(PHONE_COUNTER.incrementAndGet()));
        var account = VendorStaffAccount.registerViaPhone(phone, Instant.now());
        staffAccounts.save(account);
        var result = registrationService.submitRegistration(
            account.id(), "Secret-Pass-1", "Naddina SARL", "Naddina Grill", phone,
            Email.of("owner@amansigrill.ml"), BusinessType.RESTAURANT, file("certificate"), "Ibrahim Traore",
            IdDocumentType.PASSPORT, file("idFront"), file("idBack"), null, topLevelCategory(0), List.of(), List.of(), SessionSlot.MAIN);
        return new Registered(account.id(), result.business().id().value());
    }

    private VendorResubmission correction(UUID primaryCategoryId) {
        return correction(primaryCategoryId, PhoneNumber.of("+2237091%04d".formatted(PHONE_COUNTER.incrementAndGet())));
    }

    private VendorResubmission correction(UUID primaryCategoryId, PhoneNumber businessPhone) {
        return new VendorResubmission(
            "Naddina SARL", "Naddina Grill Hamdallaye", businessPhone, Email.of("owner@amansigrill.ml"),
            BusinessType.RESTAURANT, primaryCategoryId, List.of(), "Ibrahim Traore", IdDocumentType.PASSPORT,
            null, file("logo"), null, null);
    }

    private BusinessStatus statusOf(UUID businessId) {
        return businesses.findById(TenantId.of(businessId)).orElseThrow().status();
    }

    @Test
    void aRejectedOwnerSeesTheReasonAndTheSubmittedDetailsToCorrect() {
        var registered = registerBusiness();
        actAsAdmin(Permission.BUSINESS_REJECT);
        reviewService.reject(registered.businessId(), "The business certificate is not readable");

        var view = resubmissionService.viewOf(registered.staffAccountId());

        assertThat(view.status()).isEqualTo(BusinessStatus.REJECTED);
        assertThat(view.rejectionReason()).isEqualTo("The business certificate is not readable");
        assertThat(view.canResubmit()).isTrue();
        assertThat(view.displayName()).isEqualTo("Naddina Grill");
        assertThat(view.primaryCategoryId()).isEqualTo(topLevelCategory(0));
        assertThat(view.certificateUrl()).isNotNull().endsWith("?signed=true");
        assertThat(view.ownerIdFrontUrl()).isNotNull().endsWith("?signed=true");
    }

    @Test
    void correctingTheApplicationSendsItBackForReviewAndClearsTheRejection() {
        var registered = registerBusiness();
        actAsAdmin(Permission.BUSINESS_REJECT, Permission.BUSINESS_READ);
        reviewService.reject(registered.businessId(), "Please add your logo and fix the display name");

        resubmissionService.resubmit(registered.staffAccountId(), correction(topLevelCategory(1)));

        var business = businesses.findById(TenantId.of(registered.businessId())).orElseThrow();
        assertThat(business.status()).isEqualTo(BusinessStatus.PENDING_REVIEW);
        assertThat(business.rejectionReason()).isNull();
        assertThat(business.displayName()).isEqualTo("Naddina Grill Hamdallaye");
        assertThat(business.logoUrl()).isNotNull();
        assertThat(business.resubmissionCount()).isEqualTo(1);
        assertThat(businesses.findCategoryIds(business.id())).containsExactly(topLevelCategory(1));
        var summary = reviewService.list(false).stream()
            .filter(item -> item.id().equals(registered.businessId())).findFirst().orElseThrow();
        assertThat(summary.resubmissionCount()).isEqualTo(1);
        assertThat(summary.status()).isEqualTo(BusinessStatus.PENDING_REVIEW);
    }

    @Test
    void anOwnerKeepsExistingDocumentsWhenNoneIsReplaced() {
        var registered = registerBusiness();
        actAsAdmin(Permission.BUSINESS_REJECT);
        reviewService.reject(registered.businessId(), "Fix the name");
        var beforeCertificate = businesses.findById(TenantId.of(registered.businessId())).orElseThrow().certificateDocumentUrl();
        var beforeIdFront = staffAccounts.findById(registered.staffAccountId()).orElseThrow().ownerIdentity().idFrontUrl();

        resubmissionService.resubmit(registered.staffAccountId(), correction(topLevelCategory(0)));

        var after = businesses.findById(TenantId.of(registered.businessId())).orElseThrow();
        assertThat(after.certificateDocumentUrl()).isEqualTo(beforeCertificate);
        assertThat(staffAccounts.findById(registered.staffAccountId()).orElseThrow().ownerIdentity().idFrontUrl())
            .isEqualTo(beforeIdFront);
    }

    @Test
    void aFinalRejectionCannotBeResubmitted() {
        var registered = registerBusiness();
        actAsAdmin(Permission.BUSINESS_REJECT);
        reviewService.reject(registered.businessId(), "Fraudulent registration documents", false);

        assertThat(resubmissionService.viewOf(registered.staffAccountId()).canResubmit()).isFalse();
        assertThatThrownBy(() -> resubmissionService.resubmit(registered.staffAccountId(), correction(topLevelCategory(0))))
            .isInstanceOf(DomainException.class);
        assertThat(statusOf(registered.businessId())).isEqualTo(BusinessStatus.REJECTED);
    }

    @Test
    void anApplicationThatIsNotRejectedCannotBeChanged() {
        var registered = registerBusiness();

        assertThatThrownBy(() -> resubmissionService.resubmit(registered.staffAccountId(), correction(topLevelCategory(0))))
            .isInstanceOf(DomainException.class);
        assertThat(businesses.findById(TenantId.of(registered.businessId())).orElseThrow().displayName()).isEqualTo("Naddina Grill");
    }

    @Test
    void aCorrectionPointingAtAnUnknownCategoryIsRefusedAndNothingChanges() {
        var registered = registerBusiness();
        actAsAdmin(Permission.BUSINESS_REJECT);
        reviewService.reject(registered.businessId(), "Fix the category");

        assertThatThrownBy(() -> resubmissionService.resubmit(registered.staffAccountId(), correction(UUID.randomUUID())))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThat(statusOf(registered.businessId())).isEqualTo(BusinessStatus.REJECTED);
    }

    @Test
    void rejectingAndResubmittingAreBothRecordedInTheAuditLog() {
        var registered = registerBusiness();
        actAsAdmin(Permission.BUSINESS_REJECT);
        reviewService.reject(registered.businessId(), "Blurry certificate");
        resubmissionService.resubmit(registered.staffAccountId(), correction(topLevelCategory(0)));

        actAsAdmin(Permission.AUDIT_LOG_READ);
        var actions = auditLogService.search(
            new AuditLogFilter(null, null, "Business", AuditResult.SUCCESS, null, null), 0, 100).entries().stream()
            .map(view -> view.entry())
            .filter(entry -> registered.businessId().toString().equals(entry.resourceId()))
            .map(entry -> entry.action())
            .toList();

        assertThat(actions).contains("BUSINESS_REJECTED", "BUSINESS_RESUBMITTED");
    }

    private VendorStaffAccount newOwner() {
        var account = VendorStaffAccount.registerViaPhone(
            PhoneNumber.of("+2237092%04d".formatted(PHONE_COUNTER.incrementAndGet())), Instant.now());
        staffAccounts.save(account);
        return account;
    }

    private void register(VendorStaffAccount owner, PhoneNumber businessPhone, MockMultipartFile idBack) {
        registrationService.submitRegistration(
            owner.id(), "Secret-Pass-1", "Other SARL", "Other Grill", businessPhone, Email.of("other@grill.ml"),
            BusinessType.RESTAURANT, file("certificate"), "Awa Traore", IdDocumentType.PASSPORT, file("idFront"),
            idBack, null, topLevelCategory(0), List.of(), List.of(), SessionSlot.MAIN);
    }

    @Test
    void aSecondRestaurantCannotRegisterOrResubmitWithAPhoneNumberAlreadyUsed() {
        var first = registerBusiness();
        var usedPhone = businesses.findById(TenantId.of(first.businessId())).orElseThrow().businessPhoneNumber();
        var second = registerBusiness();
        actAsAdmin(Permission.BUSINESS_REJECT);
        reviewService.reject(second.businessId(), "Wrong phone number");

        assertThatThrownBy(() -> register(newOwner(), usedPhone, file("idBack")))
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("BUSINESS_PHONE_TAKEN"));
        assertThatThrownBy(() -> resubmissionService.resubmit(
                second.staffAccountId(), correction(topLevelCategory(0), usedPhone)))
            .isInstanceOf(ConflictException.class);
        assertThat(statusOf(second.businessId())).isEqualTo(BusinessStatus.REJECTED);
    }

    @Test
    void aRegistrationWithAnEmptyDocumentIsRefusedAndNeverReachesTheAdmin() {
        var owner = newOwner();
        var empty = new MockMultipartFile("idBack", "idBack.jpg", "image/jpeg", new byte[0]);

        assertThatThrownBy(() -> register(owner, PhoneNumber.of("+22370939999"), empty))
            .isInstanceOf(DomainException.class).hasMessageContaining("identity document");

        actAsAdmin(Permission.BUSINESS_READ);
        assertThat(reviewService.list(true)).noneMatch(item -> item.displayName().equals("Other Grill"));
        assertThat(staffAccounts.findById(owner.id()).orElseThrow().isLinkedToBusiness()).isFalse();
    }
}
