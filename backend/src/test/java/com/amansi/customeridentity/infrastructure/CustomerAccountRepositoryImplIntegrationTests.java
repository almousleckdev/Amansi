package com.amansi.customeridentity.infrastructure;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class CustomerAccountRepositoryImplIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    CustomerAccountRepository repository;

    @Test
    void savingThenFindingByIdRoundTrips() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000020"), Instant.now());

        repository.save(account);
        Optional<CustomerAccount> found = repository.findById(account.id());

        assertThat(found).isPresent();
        assertThat(found.get().phoneNumber()).isEqualTo(PhoneNumber.of("+22370000020"));
        assertThat(found.get().phoneVerified()).isTrue();
    }

    @Test
    void findingByPhoneNumberWorks() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000021"), Instant.now());
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByPhoneNumber(PhoneNumber.of("+22370000021"));

        assertThat(found).isPresent();
        assertThat(found.get().id()).isEqualTo(account.id());
    }

    @Test
    void findingByGoogleSubjectWorks() {
        var account = CustomerAccount.registerViaGoogle("google-sub-integration-1", Instant.now());
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByGoogleSubject("google-sub-integration-1");

        assertThat(found).isPresent();
        assertThat(found.get().phoneVerified()).isFalse();
    }

    @Test
    void findingByAppleSubjectWorks() {
        var account = CustomerAccount.registerViaApple("apple-sub-integration-1", Instant.now());
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByAppleSubject("apple-sub-integration-1");

        assertThat(found).isPresent();
    }

    @Test
    void findingByUnknownIdReturnsEmpty() {
        Optional<CustomerAccount> found = repository.findById(UUID.randomUUID());

        assertThat(found).isEmpty();
    }

    @Test
    void updatingAnExistingAccountPersistsTheChange() {
        var account = CustomerAccount.registerViaGoogle("google-sub-integration-2", Instant.now());
        repository.save(account);

        account.verifyPhone(PhoneNumber.of("+22370000022"));
        repository.save(account);

        Optional<CustomerAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().phoneVerified()).isTrue();
        assertThat(found.get().phoneNumber()).isEqualTo(PhoneNumber.of("+22370000022"));
    }

    @Test
    void settingAPasswordHashPersistsAcrossASaveAndReload() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000023"), Instant.now());
        repository.save(account);

        account.setPasswordHash("a-bcrypt-hash");
        repository.save(account);

        Optional<CustomerAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().hasPassword()).isTrue();
        assertThat(found.get().passwordHash()).isEqualTo("a-bcrypt-hash");
    }

    @Test
    void updatingTheProfileAndAvatarPersistsAcrossASaveAndReload() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000024"), Instant.now());
        repository.save(account);

        account.updateProfile("Aïcha Traoré", Email.of("aicha@example.com"));
        account.attachAvatar("https://storage.example.com/avatars/1.png");
        repository.save(account);

        Optional<CustomerAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().name()).isEqualTo("Aïcha Traoré");
        assertThat(found.get().email()).isEqualTo(Email.of("aicha@example.com"));
        assertThat(found.get().avatarUrl()).isEqualTo("https://storage.example.com/avatars/1.png");
    }
}
