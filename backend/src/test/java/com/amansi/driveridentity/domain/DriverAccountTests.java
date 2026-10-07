package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverAccountTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @Test
    void registeringViaPhoneStartsAsPendingApproval() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000001"), NOW);

        assertThat(account.status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void approvingAPendingAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000002"), NOW);

        account.approve();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void approvingAnAlreadyRejectedAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000003"), NOW);
        account.reject("The national ID photo is unreadable.");

        assertThatThrownBy(account::approve).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void suspendingAnApprovedAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000004"), NOW);
        account.approve();

        account.suspend("Repeated late deliveries.");

        assertThat(account.status()).isEqualTo(DriverAccountStatus.SUSPENDED);
        assertThat(account.statusReason()).isEqualTo("Repeated late deliveries.");
    }

    @Test
    void suspendingAPendingAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000005"), NOW);

        assertThatThrownBy(() -> account.suspend("Reason")).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void reactivatingASuspendedAccountApprovesItAndClearsTheReason() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000006"), NOW);
        account.approve();
        account.suspend("Reason");

        account.reactivate();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.APPROVED);
        assertThat(account.statusReason()).isNull();
    }

    @Test
    void approvingASuspendedAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000010"), NOW);
        account.approve();
        account.suspend("Reason");

        assertThatThrownBy(account::approve).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void reactivatingAnAccountThatIsNotSuspendedThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000011"), NOW);
        account.approve();

        assertThatThrownBy(account::reactivate).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void deactivatingIsPossibleFromApprovedOrSuspendedOnly() {
        var approved = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000012"), NOW);
        approved.approve();
        approved.deactivate("Left the platform.");
        assertThat(approved.status()).isEqualTo(DriverAccountStatus.DEACTIVATED);
        assertThat(approved.statusReason()).isEqualTo("Left the platform.");

        var suspended = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000013"), NOW);
        suspended.approve();
        suspended.suspend("Reason");
        suspended.deactivate("Reason");
        assertThat(suspended.status()).isEqualTo(DriverAccountStatus.DEACTIVATED);

        var pending = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000014"), NOW);
        assertThatThrownBy(() -> pending.deactivate("Reason")).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void deletingIsIrreversibleAndNotAllowedWhilePending() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000015"), NOW);
        assertThatThrownBy(() -> account.delete("Reason")).isInstanceOf(IllegalStateException.class);

        account.approve();
        account.delete("Fraud.");

        assertThat(account.status()).isEqualTo(DriverAccountStatus.DELETED);
        assertThat(account.isRemoved()).isTrue();
        assertThatThrownBy(() -> account.delete("Again")).isInstanceOf(IllegalStateException.class);
        assertThatThrownBy(account::reactivate).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void suspendingDeactivatingAndDeletingEachRequireAReason() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000016"), NOW);
        account.approve();

        assertThatThrownBy(() -> account.suspend(" ")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> account.deactivate("")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> account.delete("  ")).isInstanceOf(IllegalArgumentException.class);
        assertThat(account.status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void rejectingAnApprovedAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000007"), NOW);
        account.approve();

        assertThatThrownBy(() -> account.reject("Reason")).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void rejectingRequiresAReasonAndKeepsIt() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22370000099"), NOW);

        assertThatThrownBy(() -> account.reject(" "))
            .isInstanceOf(IllegalArgumentException.class);

        account.reject("Documents are incomplete.");

        assertThat(account.statusReason()).isEqualTo("Documents are incomplete.");
    }

    @Test
    void aRejectedApplicationCanBeResubmittedByDefaultAndGoesBackToReview() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000090"), NOW);
        account.reject("Please upload all the required documents");

        assertThat(account.canResubmit()).isTrue();

        account.resubmit();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
        assertThat(account.statusReason()).isNull();
        assertThat(account.resubmissionCount()).isEqualTo(1);
    }

    @Test
    void everyResubmissionIsCounted() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000091"), NOW);

        account.reject("first");
        account.resubmit();
        account.reject("second");
        account.resubmit();

        assertThat(account.resubmissionCount()).isEqualTo(2);
    }

    @Test
    void aFinalRejectionCannotBeResubmitted() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000092"), NOW);
        account.reject("Fraudulent documents", false);

        assertThat(account.canResubmit()).isFalse();
        assertThatThrownBy(account::resubmit).isInstanceOf(com.amansi.platform.api.DomainException.class);
        assertThat(account.status()).isEqualTo(DriverAccountStatus.REJECTED);
    }

    @Test
    void onlyARejectedApplicationCanBeResubmitted() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000093"), NOW);

        assertThatThrownBy(account::resubmit).isInstanceOf(com.amansi.sharedkernel.InvalidStateTransitionException.class);
        assertThat(account.canResubmit()).isFalse();
    }
}
