package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CustomerAccountTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @Test
    void registeringViaPhoneMarksPhoneVerifiedImmediately() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000010"), NOW);

        assertThat(account.phoneVerified()).isTrue();
        assertThat(account.phoneNumber()).isEqualTo(PhoneNumber.of("+22370000010"));
        assertThat(account.createdAt()).isEqualTo(NOW);
    }

    @Test
    void signInMethodsListEveryLinkedMethodAndSkipAnUnverifiedPhone() {
        var google = CustomerAccount.registerViaGoogle("google-sub-2", NOW);
        assertThat(google.signInMethods()).containsExactly(CustomerSignInMethod.GOOGLE);

        google.verifyPhone(PhoneNumber.of("+22370000011"));
        assertThat(google.signInMethods()).containsExactly(CustomerSignInMethod.PHONE, CustomerSignInMethod.GOOGLE);

        var phone = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000012"), NOW);
        assertThat(phone.signInMethods()).containsExactly(CustomerSignInMethod.PHONE);
    }

    @Test
    void registeringViaGoogleStartsUnverified() {
        var account = CustomerAccount.registerViaGoogle("google-sub-1", NOW);

        assertThat(account.phoneVerified()).isFalse();
        assertThat(account.phoneNumber()).isNull();
        assertThat(account.googleSubject()).isEqualTo("google-sub-1");
    }

    @Test
    void registeringViaAppleStartsUnverified() {
        var account = CustomerAccount.registerViaApple("apple-sub-1", NOW);

        assertThat(account.phoneVerified()).isFalse();
        assertThat(account.appleSubject()).isEqualTo("apple-sub-1");
    }

    @Test
    void verifyingPhoneLinksTheNumberAndMarksVerified() {
        var account = CustomerAccount.registerViaGoogle("google-sub-2", NOW);

        account.verifyPhone(PhoneNumber.of("+22370000011"));

        assertThat(account.phoneVerified()).isTrue();
        assertThat(account.phoneNumber()).isEqualTo(PhoneNumber.of("+22370000011"));
    }

    @Test
    void everyNewAccountHasAUniqueId() {
        var first = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000012"), NOW);
        var second = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000013"), NOW);

        assertThat(first.id()).isNotEqualTo(second.id());
    }

    @Test
    void newAccountsHaveNoPasswordUntilOneIsSet() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000014"), NOW);

        assertThat(account.hasPassword()).isFalse();
        assertThat(account.passwordHash()).isNull();
    }

    @Test
    void settingAPasswordHashMarksTheAccountAsHavingAPassword() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000015"), NOW);

        account.setPasswordHash("hashed-value");

        assertThat(account.hasPassword()).isTrue();
        assertThat(account.passwordHash()).isEqualTo("hashed-value");
    }

    @Test
    void newAccountsHaveNoNameEmailOrAvatar() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000016"), NOW);

        assertThat(account.name()).isNull();
        assertThat(account.email()).isNull();
        assertThat(account.avatarUrl()).isNull();
    }

    @Test
    void updatingProfileSetsTheTrimmedNameAndEmail() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000017"), NOW);

        account.updateProfile("  Aïcha Traoré  ", Email.of("aicha@example.com"));

        assertThat(account.name()).isEqualTo("Aïcha Traoré");
        assertThat(account.email()).isEqualTo(Email.of("aicha@example.com"));
    }

    @Test
    void updatingProfileAllowsClearingNameAndEmail() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000018"), NOW);
        account.updateProfile("Aïcha Traoré", Email.of("aicha@example.com"));

        account.updateProfile(null, null);

        assertThat(account.name()).isNull();
        assertThat(account.email()).isNull();
    }

    @Test
    void updatingProfileRejectsANameOverTheLimit() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000019"), NOW);

        assertThatThrownBy(() -> account.updateProfile("x".repeat(101), null))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void attachingAnAvatarSetsItsUrl() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000020"), NOW);

        account.attachAvatar("https://storage.example.com/avatars/1.png");

        assertThat(account.avatarUrl()).isEqualTo("https://storage.example.com/avatars/1.png");
    }
}
