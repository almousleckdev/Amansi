package com.amansi.paymentscommission.application;

import com.amansi.deliverydispatch.application.DeliveryCompleted;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;

import java.time.Duration;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest(properties = "amansi.payouts.account-change-cooldown=PT24H")
@ActiveProfiles("test")
@Import(MutableClockConfiguration.class)
class PayoutAccountCooldownIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired MutableClock clock;
    @Autowired DriverPayoutAccountService accounts;
    @Autowired DriverWithdrawalService withdrawals;
    @Autowired DriverEarningsService earnings;
    @Autowired DriverAccountRepository driverAccounts;

    UUID driverId;

    @BeforeEach
    void setUp() {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        driverId = new DispatchScenario(driverAccounts, seed).approvedDriver();
        earnings.record(new DeliveryCompleted(
            UUID.randomUUID(), driverId, "AMS-COOL0001", Money.of(5000, CurrencyCode.XOF), clock.instant()));
    }

    @Test
    void aFreshlyChangedPayoutAccountCannotReceiveAWithdrawalUntilTheCooldownEnds() {
        accounts.save(driverId, "new-account@email.com");

        assertThatThrownBy(() -> withdrawals.request(driverId, 2000, null))
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("PAYOUT_ACCOUNT_RECENTLY_CHANGED"));

        clock.advance(Duration.ofHours(23));
        assertThatThrownBy(() -> withdrawals.request(driverId, 2000, null)).isInstanceOf(ConflictException.class);

        clock.advance(Duration.ofHours(2));
        assertThatCode(() -> withdrawals.request(driverId, 2000, null)).doesNotThrowAnyException();
    }

    @Test
    void changingTheAccountAgainRestartsTheCooldown() {
        accounts.save(driverId, "first@email.com");
        clock.advance(Duration.ofHours(25));
        accounts.save(driverId, "second@email.com");

        assertThatThrownBy(() -> withdrawals.request(driverId, 2000, null))
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("PAYOUT_ACCOUNT_RECENTLY_CHANGED"));
    }
}
