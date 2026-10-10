package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.awaitility.Awaitility.await;

@SpringBootTest
@ActiveProfiles("test")
class DriverAccountErasureIntegrationTests extends PostgresRedisIntegrationTest {

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("amansi.security.jwt-secret", () -> "a".repeat(32));
    }

    @Autowired
    DriverAccountDeletionService deletionService;

    @Autowired
    DriverAccountRepository accounts;

    @Autowired
    TokenService tokenService;

    private final JdbcTemplate seed = new JdbcTemplate(
        new DriverManagerDataSource(postgres.getJdbcUrl(), "postgres", "postgres"));

    private DriverAccount approvedRider(String phone) {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of(phone), Instant.now());
        account.approve();
        return accounts.save(account);
    }

    private void seedProfile(UUID driverId) {
        seed.update("""
            insert into driveridentity.driver_profile (id, driver_account_id, first_name, last_name, national_id_number,
              profile_photo_url, vehicle_plate_number, emergency_contact_phone, marketing_sms_consent, marketing_call_consent,
              marketing_email_consent, marketing_push_consent, marketing_chat_apps_consent, declared_good_standing, submitted, created_at)
            values (?, ?, 'Moussa', 'Keita', 'ID-1', 'in-memory://PROFILE_PHOTO', 'AB-123', '+22370000000', false, false, false, false, false, true, true, now())
            """, UUID.randomUUID(), driverId);
    }

    private int count(String sql, UUID id) {
        return seed.queryForObject(sql, Integer.class, id);
    }

    @Test
    void deletingTheAccountErasesTheIdentityAndEndsTheSessions() {
        var rider = approvedRider("+22374100001");
        tokenService.issueTokenPair(rider.id(), ActorType.DRIVER);

        deletionService.deleteOwnAccount(rider.id(), null);

        var erased = accounts.findById(rider.id()).orElseThrow();
        assertThat(erased.status()).isEqualTo(DriverAccountStatus.DELETED);
        assertThat(erased.phoneNumber().value()).startsWith("+999").isNotEqualTo("+22374100001");
        assertThat(erased.passwordHash()).isNull();
        assertThat(tokenService.currentSessionId(rider.id(), ActorType.DRIVER)).isEmpty();
        assertThat(accounts.findByPhoneNumber(PhoneNumber.of("+22374100001"))).isEmpty();
    }

    @Test
    void aPendingApplicantCanAlsoDeleteTheAccount() {
        var applicant = accounts.save(DriverAccount.registerViaPhone(PhoneNumber.of("+22374100002"), Instant.now()));

        deletionService.deleteOwnAccount(applicant.id(), null);

        assertThat(accounts.findById(applicant.id()).orElseThrow().status()).isEqualTo(DriverAccountStatus.DELETED);
    }

    @Test
    void theProfileSupportRequestsAndPayoutDetailsAreRemoved() {
        var rider = approvedRider("+22374100003");
        var id = rider.id();
        seedProfile(id);
        seed.update("insert into driveridentity.driver_support_request (id, driver_id, category, message, status, created_at) values (?, ?, 'OTHER', 'Mon numéro', 'OPEN', now())", UUID.randomUUID(), id);
        seed.update("insert into paymentscommission.driver_payout_account (driver_id, provider, account_reference, updated_at) values (?, 'STRIPE_TEST', '+22370000001', now())", id);
        seed.update("insert into notifications.device_token (account_id, token, platform, locale, updated_at) values (?, 't2', 'ANDROID', 'fr', now())", id);
        seed.update("insert into paymentscommission.driver_earning (id, driver_id, delivery_task_id, order_reference, amount_minor_units, currency, earned_at) values (?, ?, ?, 'AM-9', 5000, 'XOF', now())", UUID.randomUUID(), id, UUID.randomUUID());
        seed.update("insert into paymentscommission.driver_withdrawal (id, driver_id, amount_minor_units, currency, status, provider, account_reference, requested_at, resolved_at) values (?, ?, 5000, 'XOF', 'PAID', 'STRIPE_TEST', '+22370000001', now(), now())", UUID.randomUUID(), id);

        deletionService.deleteOwnAccount(id, null);

        await().atMost(Duration.ofSeconds(20)).untilAsserted(() -> {
            assertThat(count("select count(*) from driveridentity.driver_profile where driver_account_id = ?", id)).isZero();
            assertThat(count("select count(*) from driveridentity.driver_support_request where driver_id = ?", id)).isZero();
            assertThat(count("select count(*) from paymentscommission.driver_payout_account where driver_id = ?", id)).isZero();
            assertThat(count("select count(*) from notifications.device_token where account_id = ?", id)).isZero();
        });
        assertThat(count("select count(*) from paymentscommission.driver_withdrawal where driver_id = ? and account_reference <> ''", id)).isZero();
        assertThat(count("select count(*) from paymentscommission.driver_withdrawal where driver_id = ?", id)).isEqualTo(1);
        assertThat(count("select count(*) from paymentscommission.driver_earning where driver_id = ?", id)).isEqualTo(1);
    }

    @Test
    void earningsStillWaitingToBePaidOutBlockTheDeletion() {
        var rider = approvedRider("+22374100004");
        seed.update("insert into paymentscommission.driver_earning (id, driver_id, delivery_task_id, order_reference, amount_minor_units, currency, earned_at) values (?, ?, ?, 'AM-8', 5000, 'XOF', now())", UUID.randomUUID(), rider.id(), UUID.randomUUID());

        assertThatThrownBy(() -> deletionService.deleteOwnAccount(rider.id(), null))
            .isInstanceOf(ConflictException.class)
            .satisfies(failure -> assertThat(((ConflictException) failure).code()).isEqualTo("ACCOUNT_DELETION_BLOCKED_UNPAID_EARNINGS"));
        assertThat(accounts.findById(rider.id()).orElseThrow().status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void aDeliveryInProgressBlocksTheDeletion() {
        var rider = approvedRider("+22374100005");
        seed.update("""
            insert into deliverydispatch.delivery_task (id, order_id, business_id, customer_id, order_reference, status, delivery_code, pickup_name,
              pickup_address, pickup_latitude, pickup_longitude, dropoff_landmark, dropoff_latitude, dropoff_longitude, item_count,
              delivery_distance_meters, delivery_fee_minor_units, driver_earning_minor_units, currency, created_at, updated_at, driver_id)
            values (?, ?, ?, ?, 'AM-7', 'PICKED_UP', '1234', 'Chez Awa', 'Rue 1', 12.6, -8.0, 'Mosque', 12.6, -8.0, 1, 1000, 500, 400, 'XOF', now(), now(), ?)
            """, UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), rider.id());

        assertThatThrownBy(() -> deletionService.deleteOwnAccount(rider.id(), null))
            .isInstanceOf(ConflictException.class)
            .satisfies(failure -> assertThat(((ConflictException) failure).code()).isEqualTo("ACCOUNT_DELETION_BLOCKED_ACTIVE_DELIVERY"));
    }
}
