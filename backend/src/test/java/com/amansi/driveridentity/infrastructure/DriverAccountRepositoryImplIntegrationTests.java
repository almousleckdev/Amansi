package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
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
class DriverAccountRepositoryImplIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    DriverAccountRepository repository;

    @Test
    void savingThenFindingByIdRoundTrips() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000010"), Instant.now());

        repository.save(account);
        Optional<DriverAccount> found = repository.findById(account.id());

        assertThat(found).isPresent();
        assertThat(found.get().status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void findingByPhoneNumberWorks() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000011"), Instant.now());
        repository.save(account);

        Optional<DriverAccount> found = repository.findByPhoneNumber(PhoneNumber.of("+22373000011"));

        assertThat(found).isPresent();
        assertThat(found.get().id()).isEqualTo(account.id());
    }

    @Test
    void statusChangesPersistAcrossSaves() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000012"), Instant.now());
        repository.save(account);

        account.approve();
        repository.save(account);

        Optional<DriverAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void findingByUnknownIdReturnsEmpty() {
        Optional<DriverAccount> found = repository.findById(UUID.randomUUID());

        assertThat(found).isEmpty();
    }
}
