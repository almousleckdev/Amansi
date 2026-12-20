package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.InvalidStateTransitionException;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class BusinessTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");
    private static final Instant LATER = Instant.parse("2024-01-02T00:00:00Z");
    private static final PhoneNumber BUSINESS_PHONE = PhoneNumber.of("+22370000050");
    private static final Email BUSINESS_EMAIL = Email.of("owner@amansigrill.ml");

    @Test
    void registeringStartsPendingReviewWithNoOwner() {
        var business = pendingReview();

        assertThat(business.status()).isEqualTo(BusinessStatus.PENDING_REVIEW);
        assertThat(business.ownerStaffAccountId()).isNull();
        assertThat(business.isActive()).isFalse();
        assertThat(business.certificateDocumentUrl()).isNull();
        assertThat(business.businessPhoneNumber()).isEqualTo(BUSINESS_PHONE);
        assertThat(business.businessEmail()).isEqualTo(BUSINESS_EMAIL);
    }

    @Test
    void attachingACertificateRecordsItsUrl() {
        var business = pendingReview();

        business.attachCertificate("in-memory://certificate/1", LATER);

        assertThat(business.certificateDocumentUrl()).isEqualTo("in-memory://certificate/1");
        assertThat(business.updatedAt()).isEqualTo(LATER);
    }

    @Test
    void aNewBusinessHasNoCoverImage() {
        assertThat(pendingReview().coverImageUrl()).isNull();
    }

    @Test
    void attachingACoverImageRecordsItsUrl() {
        var business = pendingReview();

        business.attachCoverImage("in-memory://cover/1", LATER);

        assertThat(business.coverImageUrl()).isEqualTo("in-memory://cover/1");
        assertThat(business.updatedAt()).isEqualTo(LATER);
    }

    @Test
    void replacingTheCoverImageKeepsOnlyTheNewUrl() {
        var business = pendingReview();
        business.attachCoverImage("in-memory://cover/1", NOW);

        business.attachCoverImage("in-memory://cover/2", LATER);

        assertThat(business.coverImageUrl()).isEqualTo("in-memory://cover/2");
    }

    @Test
    void removingTheCoverImageClearsIt() {
        var business = pendingReview();
        business.attachCoverImage("in-memory://cover/1", NOW);

        business.removeCoverImage(LATER);

        assertThat(business.coverImageUrl()).isNull();
        assertThat(business.updatedAt()).isEqualTo(LATER);
    }

    @Test
    void approvingAPendingReviewBusinessActivatesIt() {
        var business = pendingReview();

        business.approve(LATER);

        assertThat(business.status()).isEqualTo(BusinessStatus.ACTIVE);
        assertThat(business.isActive()).isTrue();
        assertThat(business.updatedAt()).isEqualTo(LATER);
    }

    @Test
    void approvingAnAlreadyActiveBusinessThrows() {
        var business = pendingReview();
        business.approve(NOW);

        assertThatThrownBy(() -> business.approve(LATER)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void suspendingAnActiveBusinessSucceeds() {
        var business = pendingReview();
        business.approve(NOW);

        business.suspend("  Unpaid commission.  ", LATER);

        assertThat(business.status()).isEqualTo(BusinessStatus.SUSPENDED);
        assertThat(business.statusReason()).isEqualTo("Unpaid commission.");
    }

    @Test
    void suspendingAPendingReviewBusinessThrows() {
        var business = pendingReview();

        assertThatThrownBy(() -> business.suspend("Reason", NOW)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void reactivatingASuspendedBusinessSucceeds() {
        var business = pendingReview();
        business.approve(NOW);
        business.suspend("Reason", NOW);

        business.reactivate(LATER);

        assertThat(business.status()).isEqualTo(BusinessStatus.ACTIVE);
        assertThat(business.statusReason()).isNull();
    }

    @Test
    void reactivatingAnActiveBusinessThrows() {
        var business = pendingReview();
        business.approve(NOW);

        assertThatThrownBy(() -> business.reactivate(LATER)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void deactivatingFromActiveOrSuspendedSucceeds() {
        var fromActive = pendingReview();
        fromActive.approve(NOW);
        fromActive.deactivate("Closed permanently.", LATER);
        assertThat(fromActive.status()).isEqualTo(BusinessStatus.DEACTIVATED);

        var fromSuspended = pendingReview();
        fromSuspended.approve(NOW);
        fromSuspended.suspend("Reason", NOW);
        fromSuspended.deactivate("Closed permanently.", LATER);
        assertThat(fromSuspended.status()).isEqualTo(BusinessStatus.DEACTIVATED);
    }

    @Test
    void deactivatingAPendingReviewBusinessThrows() {
        var business = pendingReview();

        assertThatThrownBy(() -> business.deactivate("Reason", NOW)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void deactivationIsTerminal() {
        var business = pendingReview();
        business.approve(NOW);
        business.deactivate("Reason", NOW);

        assertThatThrownBy(() -> business.approve(LATER)).isInstanceOf(IllegalStateException.class);
        assertThatThrownBy(() -> business.reactivate(LATER)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void suspendingAndDeactivatingRequireAReason() {
        var business = pendingReview();
        business.approve(NOW);

        assertThatThrownBy(() -> business.suspend(" ", LATER)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> business.deactivate("", LATER)).isInstanceOf(IllegalArgumentException.class);
        assertThat(business.status()).isEqualTo(BusinessStatus.ACTIVE);
    }

    @Test
    void deletingIsPossibleFromAnyStatusExceptDeletedAndNeedsAReason() {
        for (var prepare : java.util.List.<java.util.function.Consumer<Business>>of(
                business -> { },
                business -> business.reject("Bad documents", NOW),
                business -> business.approve(NOW),
                business -> { business.approve(NOW); business.suspend("Reason", NOW); },
                business -> { business.approve(NOW); business.deactivate("Reason", NOW); })) {
            var business = pendingReview();
            prepare.accept(business);

            assertThatThrownBy(() -> business.delete(" ", LATER)).isInstanceOf(IllegalArgumentException.class);
            business.delete("Fraudulent business.", LATER);

            assertThat(business.status()).isEqualTo(BusinessStatus.DELETED);
            assertThat(business.statusReason()).isEqualTo("Fraudulent business.");
            assertThatThrownBy(() -> business.delete("Again", LATER)).isInstanceOf(IllegalStateException.class);
            assertThatThrownBy(() -> business.approve(LATER)).isInstanceOf(IllegalStateException.class);
            assertThatThrownBy(() -> business.reactivate(LATER)).isInstanceOf(IllegalStateException.class);
        }
    }

    @Test
    void assigningAnOwnerRecordsTheReference() {
        var business = pendingReview();
        var ownerStaffAccountId = UUID.randomUUID();

        business.assignOwner(ownerStaffAccountId, LATER);

        assertThat(business.ownerStaffAccountId()).isEqualTo(ownerStaffAccountId);
    }

    @Test
    void rejectingAPendingBusinessKeepsTheTrimmedReason() {
        var business = pendingReview();

        business.reject("  Certificate is expired.  ", LATER);

        assertThat(business.status()).isEqualTo(BusinessStatus.REJECTED);
        assertThat(business.rejectionReason()).isEqualTo("Certificate is expired.");
        assertThat(business.isActive()).isFalse();
    }

    @Test
    void rejectingWithoutAReasonIsRefused() {
        var business = pendingReview();

        assertThatThrownBy(() -> business.reject(" ", LATER)).isInstanceOf(IllegalArgumentException.class);
        assertThat(business.status()).isEqualTo(BusinessStatus.PENDING_REVIEW);
    }

    @Test
    void onlyAPendingBusinessCanBeRejected() {
        var business = pendingReview();
        business.approve(LATER);

        assertThatThrownBy(() -> business.reject("Too late", LATER)).isInstanceOf(IllegalStateException.class);
    }

    private Business pendingReview() {
        return Business.registerPendingReview(
            "Naddina SARL", "Naddina Grill", BUSINESS_PHONE, BUSINESS_EMAIL, BusinessType.RESTAURANT, NOW);
    }

    @Test
    void updatingTheProfileChangesTheEditableFieldsAndTrimsThem() {
        var business = pendingReview();

        business.updateProfile(
            "  Naddina Kitchen ", "  Grills and stews.  ", PhoneNumber.of("+22370000060"), Email.of("hello@amansi.ml"), LATER);

        assertThat(business.displayName()).isEqualTo("Naddina Kitchen");
        assertThat(business.description()).isEqualTo("Grills and stews.");
        assertThat(business.businessPhoneNumber()).isEqualTo(PhoneNumber.of("+22370000060"));
        assertThat(business.legalName()).isEqualTo("Naddina SARL");
        assertThat(business.updatedAt()).isEqualTo(LATER);
    }

    @Test
    void updatingTheProfileWithABlankDisplayNameIsRefusedAndBlankDescriptionClears() {
        var business = pendingReview();

        assertThatThrownBy(() -> business.updateProfile(" ", null, BUSINESS_PHONE, BUSINESS_EMAIL, LATER))
            .isInstanceOf(IllegalArgumentException.class);

        business.updateProfile("Naddina Grill", "   ", BUSINESS_PHONE, BUSINESS_EMAIL, LATER);
        assertThat(business.description()).isNull();
    }

    @Test
    void aRejectedBusinessCanBeCorrectedAndResubmittedBackIntoReview() {
        var business = Business.registerPendingReview(
            "Legal", "Display", PhoneNumber.of("+22370000400"), Email.of("o@example.ml"), BusinessType.RESTAURANT, NOW);
        business.reject("Fix the certificate", NOW);

        assertThat(business.canResubmit()).isTrue();
        business.reviseRegistration(
            "Legal 2", "Display 2", PhoneNumber.of("+22370000401"), Email.of("o2@example.ml"), BusinessType.FAST_FOOD, NOW);
        business.resubmit(NOW.plusSeconds(60));

        assertThat(business.status()).isEqualTo(BusinessStatus.PENDING_REVIEW);
        assertThat(business.rejectionReason()).isNull();
        assertThat(business.resubmissionCount()).isEqualTo(1);
        assertThat(business.displayName()).isEqualTo("Display 2");
        assertThat(business.businessType()).isEqualTo(BusinessType.FAST_FOOD);
    }

    @Test
    void aFinalRejectionCannotBeCorrectedOrResubmitted() {
        var business = Business.registerPendingReview(
            "Legal", "Display", PhoneNumber.of("+22370000402"), Email.of("o@example.ml"), BusinessType.RESTAURANT, NOW);
        business.reject("Fraud", false, NOW);

        assertThat(business.canResubmit()).isFalse();
        assertThatThrownBy(() -> business.resubmit(NOW)).isInstanceOf(com.amansi.platform.api.DomainException.class);
        assertThatThrownBy(() -> business.reviseRegistration(
                "L", "D", PhoneNumber.of("+22370000403"), Email.of("o3@example.ml"), BusinessType.RESTAURANT, NOW))
            .isInstanceOf(com.amansi.platform.api.DomainException.class);
    }

    @Test
    void onlyARejectedBusinessCanBeResubmitted() {
        var business = Business.registerPendingReview(
            "Legal", "Display", PhoneNumber.of("+22370000404"), Email.of("o@example.ml"), BusinessType.RESTAURANT, NOW);

        assertThatThrownBy(() -> business.resubmit(NOW)).isInstanceOf(InvalidStateTransitionException.class);
    }
}
