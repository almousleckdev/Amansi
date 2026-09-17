package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverAccountTests {

    @Test
    void registeringViaPhoneStartsAsPendingApproval() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000001"));

        assertThat(account.status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void approvingAPendingAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000002"));

        account.approve();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void approvingAnAlreadyRejectedAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000003"));
        account.reject();

        assertThatThrownBy(account::approve).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void suspendingAnApprovedAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000004"));
        account.approve();

        account.suspend();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.SUSPENDED);
    }

    @Test
    void suspendingAPendingAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000005"));

        assertThatThrownBy(account::suspend).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void reApprovingASuspendedAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000006"));
        account.approve();
        account.suspend();

        account.approve();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void rejectingAnApprovedAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000007"));
        account.approve();

        assertThatThrownBy(account::reject).isInstanceOf(IllegalStateException.class);
    }
}
