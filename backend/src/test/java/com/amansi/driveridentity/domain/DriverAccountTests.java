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

        account.suspend();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.SUSPENDED);
    }

    @Test
    void suspendingAPendingAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000005"), NOW);

        assertThatThrownBy(account::suspend).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void reApprovingASuspendedAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000006"), NOW);
        account.approve();
        account.suspend();

        account.approve();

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

        assertThat(account.rejectionReason()).isEqualTo("Documents are incomplete.");
    }
}
