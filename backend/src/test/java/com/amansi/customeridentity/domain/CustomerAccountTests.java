package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class CustomerAccountTests {

    @Test
    void registeringViaPhoneMarksPhoneVerifiedImmediately() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000010"));

        assertThat(account.phoneVerified()).isTrue();
        assertThat(account.phoneNumber()).isEqualTo(PhoneNumber.of("+22370000010"));
    }

    @Test
    void registeringViaGoogleStartsUnverified() {
        var account = CustomerAccount.registerViaGoogle("google-sub-1");

        assertThat(account.phoneVerified()).isFalse();
        assertThat(account.phoneNumber()).isNull();
        assertThat(account.googleSubject()).isEqualTo("google-sub-1");
    }

    @Test
    void registeringViaAppleStartsUnverified() {
        var account = CustomerAccount.registerViaApple("apple-sub-1");

        assertThat(account.phoneVerified()).isFalse();
        assertThat(account.appleSubject()).isEqualTo("apple-sub-1");
    }

    @Test
    void verifyingPhoneLinksTheNumberAndMarksVerified() {
        var account = CustomerAccount.registerViaGoogle("google-sub-2");

        account.verifyPhone(PhoneNumber.of("+22370000011"));

        assertThat(account.phoneVerified()).isTrue();
        assertThat(account.phoneNumber()).isEqualTo(PhoneNumber.of("+22370000011"));
    }

    @Test
    void everyNewAccountHasAUniqueId() {
        var first = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000012"));
        var second = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000013"));

        assertThat(first.id()).isNotEqualTo(second.id());
    }
}
