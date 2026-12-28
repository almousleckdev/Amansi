package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerAccountStatus;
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
class CustomerAccountErasureIntegrationTests extends PostgresRedisIntegrationTest {

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("amansi.security.jwt-secret", () -> "a".repeat(32));
    }

    @Autowired
    CustomerProfileService profileService;

    @Autowired
    CustomerAccountRepository accountRepository;

    @Autowired
    TokenService tokenService;

    @Autowired
    org.springframework.security.crypto.password.PasswordEncoder passwordEncoder;

    private static final String PASSWORD = "Secret123!";

    private final JdbcTemplate seed = new JdbcTemplate(
        new DriverManagerDataSource(postgres.getJdbcUrl(), "postgres", "postgres"));

    private CustomerAccount registered(String phone) {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of(phone), Instant.now());
        account.updateProfile("Aïcha Traoré", com.amansi.sharedkernel.Email.of("aicha@example.com"));
        account.setPasswordHash(passwordEncoder.encode(PASSWORD));
        return accountRepository.save(account);
    }

    private int count(String sql, UUID id) {
        return seed.queryForObject(sql, Integer.class, id);
    }

    @Test
    void deletingTheAccountErasesTheIdentityAndEndsTheSessions() {
        var account = registered("+22373100001");
        tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);

        profileService.deleteAccount(account.id(), PASSWORD);

        var erased = accountRepository.findById(account.id()).orElseThrow();
        assertThat(erased.status()).isEqualTo(CustomerAccountStatus.DELETED);
        assertThat(erased.phoneNumber()).isNull();
        assertThat(erased.name()).isNull();
        assertThat(erased.email()).isNull();
        assertThat(erased.passwordHash()).isNull();
        assertThat(erased.avatarUrl()).isNull();
        assertThat(tokenService.currentSessionId(account.id(), ActorType.CUSTOMER)).isEmpty();
    }

    @Test
    void thePhoneNumberCanRegisterAgainAfterTheAccountIsDeleted() {
        var account = registered("+22373100002");

        profileService.deleteAccount(account.id(), PASSWORD);

        assertThat(accountRepository.findByPhoneNumber(PhoneNumber.of("+22373100002"))).isEmpty();
    }

    @Test
    void everyPersonalRecordIsRemovedAcrossTheModules() {
        var account = registered("+22373100003");
        var id = account.id();
        var business = UUID.randomUUID();
        seed.update("insert into addressesgeo.customer_address (id, customer_id, label, landmark, latitude, longitude, is_default, created_at, updated_at) values (?, ?, 'Home', 'Near the mosque', 12.6, -8.0, true, now(), now())", UUID.randomUUID(), id);
        seed.update("insert into wishlist.item (customer_id, business_id, created_at) values (?, ?, now())", id, business);
        seed.update("insert into footprint.visit (customer_id, business_id, last_viewed_at) values (?, ?, now())", id, business);
        seed.update("insert into notifications.notification (id, recipient_id, type, created_at) values (?, ?, 'X', now())", UUID.randomUUID(), id);
        seed.update("insert into notifications.device_token (account_id, token, platform, locale, updated_at) values (?, 't1', 'ANDROID', 'fr', now())", id);
        var conversation = UUID.randomUUID();
        seed.update("insert into chat.conversation (id, kind, party_a_role, party_a_id, party_b_role, party_b_id, status, created_at) values (?, 'CUSTOMER_VENDOR', 'CUSTOMER', ?, 'VENDOR', ?, 'ACTIVE', now())", conversation, id, business);
        seed.update("insert into chat.message (id, conversation_id, sequence, sender_role, sender_id, sender_account_id, client_message_id, kind, body, created_at) values (?, ?, 1, 'CUSTOMER', ?, ?, ?, 'TEXT', 'Bonjour', now())", UUID.randomUUID(), conversation, id, id, UUID.randomUUID());
        seed.update("insert into chat.voice_upload (id, conversation_id, uploader_role, uploader_id, uploader_account_id, url, duration_ms, created_at) values (?, ?, 'CUSTOMER', ?, ?, 'in-memory://voice', 3000, now())", UUID.randomUUID(), conversation, id, id);
        var order = UUID.randomUUID();
        seed.update("""
            insert into cartordering.orders (id, customer_id, business_id, location_id, business_display_name, location_name, reference, status,
              delivery_latitude, delivery_longitude, delivery_landmark, delivery_street, delivery_recipient_name, delivery_recipient_phone,
              distance_meters, subtotal_minor_units, delivery_fee_minor_units, commission_minor_units, total_minor_units, currency, placed_at, updated_at)
            values (?, ?, ?, ?, 'Chez Awa', 'Bamako', 'AM-1', 'DELIVERED', 12.6, -8.0, 'Near the mosque', 'Rue 12', 'Aïcha', '+22373100003',
              1000, 5000, 500, 250, 5500, 'XOF', now(), now())
            """, order, id, business, UUID.randomUUID());

        profileService.deleteAccount(id, PASSWORD);

        await().atMost(Duration.ofSeconds(20)).untilAsserted(() -> {
            assertThat(count("select count(*) from addressesgeo.customer_address where customer_id = ?", id)).isZero();
            assertThat(count("select count(*) from wishlist.item where customer_id = ?", id)).isZero();
            assertThat(count("select count(*) from footprint.visit where customer_id = ?", id)).isZero();
            assertThat(count("select count(*) from notifications.notification where recipient_id = ?", id)).isZero();
            assertThat(count("select count(*) from notifications.device_token where account_id = ?", id)).isZero();
            assertThat(count("select count(*) from chat.message where sender_account_id = ?", id)).isZero();
            assertThat(count("select count(*) from chat.voice_upload where uploader_account_id = ?", id)).isZero();
            assertThat(count("select count(*) from chat.conversation where party_a_id = ?", id)).isZero();
        });
        var remaining = seed.queryForMap(
            "select delivery_street, delivery_recipient_name, delivery_recipient_phone, delivery_landmark, total_minor_units from cartordering.orders where id = ?", order);
        assertThat(remaining.get("delivery_street")).isNull();
        assertThat(remaining.get("delivery_recipient_name")).isNull();
        assertThat(remaining.get("delivery_recipient_phone")).isNull();
        assertThat(remaining.get("delivery_landmark")).isEqualTo("");
        assertThat(remaining.get("total_minor_units")).isEqualTo(5500L);
    }

    @Test
    void anOrderStillInProgressBlocksTheDeletion() {
        var account = registered("+22373100004");
        seed.update("""
            insert into cartordering.orders (id, customer_id, business_id, location_id, business_display_name, location_name, reference, status,
              delivery_latitude, delivery_longitude, delivery_landmark, distance_meters, subtotal_minor_units, delivery_fee_minor_units,
              commission_minor_units, total_minor_units, currency, placed_at, updated_at)
            values (?, ?, ?, ?, 'Chez Awa', 'Bamako', 'AM-2', 'PREPARING', 12.6, -8.0, 'Near the mosque', 1000, 5000, 500, 250, 5500, 'XOF', now(), now())
            """, UUID.randomUUID(), account.id(), UUID.randomUUID(), UUID.randomUUID());

        assertThatThrownBy(() -> profileService.deleteAccount(account.id(), PASSWORD))
            .isInstanceOf(ConflictException.class)
            .satisfies(failure -> assertThat(((ConflictException) failure).code()).isEqualTo("ACCOUNT_DELETION_BLOCKED_ACTIVE_ORDERS"));

        assertThat(accountRepository.findById(account.id()).orElseThrow().status()).isEqualTo(CustomerAccountStatus.ACTIVE);
    }
}
