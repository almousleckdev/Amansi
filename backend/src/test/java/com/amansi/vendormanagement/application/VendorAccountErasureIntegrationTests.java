package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.ConflictException;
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
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.awaitility.Awaitility.await;

@SpringBootTest
@ActiveProfiles("test")
class VendorAccountErasureIntegrationTests extends PostgresRedisIntegrationTest {

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("amansi.security.jwt-secret", () -> "a".repeat(32));
    }

    @Autowired
    VendorAccountDeletionService deletionService;

    @Autowired
    TokenService tokenService;

    @Autowired
    org.springframework.security.crypto.password.PasswordEncoder passwordEncoder;

    private static final String PASSWORD = "Secret123!";

    private final JdbcTemplate seed = new JdbcTemplate(
        new DriverManagerDataSource(postgres.getJdbcUrl(), "postgres", "postgres"));

    private UUID business(String legalName) {
        var id = UUID.randomUUID();
        seed.update("""
            insert into vendormanagement.business (id, legal_name, display_name, status, business_type, created_at, updated_at,
              business_phone_number, business_email, certificate_document_url, logo_url, description)
            values (?, ?, 'Chez Awa', 'ACTIVE', 'RESTAURANT', now(), now(), '+22370000009', 'awa@example.com',
              'in-memory://CERT', 'in-memory://LOGO', 'Cuisine malienne')
            """, id, legalName);
        return id;
    }

    private UUID staff(UUID businessId, String phone, String role) {
        var id = UUID.randomUUID();
        seed.update("""
            insert into vendormanagement.vendor_staff_account (id, business_id, phone_number, role, location_scope_type, created_at,
              owner_full_name, owner_id_document_type, owner_id_front_url, owner_id_back_url, password_hash)
            values (?, ?, ?, ?, 'ALL', now(), ?, ?, ?, ?, ?)
            """, id, businessId, phone, role,
            role.equals("OWNER") ? "Awa Coulibaly" : null, role.equals("OWNER") ? "NATIONAL_ID" : null,
            role.equals("OWNER") ? "in-memory://ID_FRONT" : null, role.equals("OWNER") ? "in-memory://ID_BACK" : null, passwordEncoder.encode(PASSWORD));
        return id;
    }

    private String text(String sql, UUID id) {
        return seed.queryForObject(sql, String.class, id);
    }

    @Test
    void aManagerDeletingTheirAccountLeavesTheBusinessUntouched() {
        var businessId = business("Awa SARL 1");
        staff(businessId, "+22375100001", "OWNER");
        var manager = staff(businessId, "+22375100002", "MANAGER");
        tokenService.issueTokenPair(manager, ActorType.VENDOR_STAFF);

        deletionService.deleteOwnAccount(manager, PASSWORD);

        assertThat(text("select phone_number from vendormanagement.vendor_staff_account where id = ?", manager)).startsWith("+999");
        assertThat(text("select password_hash from vendormanagement.vendor_staff_account where id = ?", manager)).isNull();
        assertThat(seed.queryForObject("select removed from vendormanagement.vendor_staff_account where id = ?", Boolean.class, manager)).isTrue();
        assertThat(text("select status from vendormanagement.business where id = ?", businessId)).isEqualTo("ACTIVE");
        assertThat(tokenService.currentSessionId(manager, ActorType.VENDOR_STAFF)).isEmpty();
    }

    @Test
    void theOwnerDeletingTheirAccountClosesTheBusinessAndErasesItsPersonalData() {
        var businessId = business("Awa SARL 2");
        var owner = staff(businessId, "+22375100003", "OWNER");
        var manager = staff(businessId, "+22375100004", "MANAGER");
        seed.update("insert into wishlist.item (customer_id, business_id, created_at) values (?, ?, now())", UUID.randomUUID(), businessId);
        seed.update("insert into notifications.notification (id, recipient_id, type, created_at) values (?, ?, 'X', now())", UUID.randomUUID(), businessId);
        tokenService.issueTokenPair(owner, ActorType.VENDOR_STAFF);

        deletionService.deleteOwnAccount(owner, PASSWORD);

        assertThat(text("select status from vendormanagement.business where id = ?", businessId)).isEqualTo("DELETED");
        assertThat(text("select business_phone_number from vendormanagement.business where id = ?", businessId)).startsWith("+999");
        assertThat(text("select business_email from vendormanagement.business where id = ?", businessId)).endsWith("@amansi.invalid");
        assertThat(text("select certificate_document_url from vendormanagement.business where id = ?", businessId)).isNull();
        assertThat(text("select display_name from vendormanagement.business where id = ?", businessId)).isEqualTo("Chez Awa");
        assertThat(text("select owner_full_name from vendormanagement.vendor_staff_account where id = ?", owner)).isNull();
        assertThat(seed.queryForObject("select removed from vendormanagement.vendor_staff_account where id = ?", Boolean.class, manager)).isTrue();
        assertThat(tokenService.currentSessionId(owner, ActorType.VENDOR_STAFF)).isEmpty();
        await().atMost(Duration.ofSeconds(20)).untilAsserted(() -> {
            assertThat(seed.queryForObject("select count(*) from wishlist.item where business_id = ?", Integer.class, businessId)).isZero();
            assertThat(seed.queryForObject("select count(*) from notifications.notification where recipient_id = ?", Integer.class, businessId)).isZero();
        });
    }

    @Test
    void anOrderStillInProgressBlocksTheClosure() {
        var businessId = business("Awa SARL 3");
        var owner = staff(businessId, "+22375100005", "OWNER");
        seed.update("""
            insert into cartordering.orders (id, customer_id, business_id, location_id, business_display_name, location_name, reference, status,
              delivery_latitude, delivery_longitude, delivery_landmark, distance_meters, subtotal_minor_units, delivery_fee_minor_units,
              commission_minor_units, total_minor_units, currency, placed_at, updated_at)
            values (?, ?, ?, ?, 'Chez Awa', 'Bamako', 'AM-30', 'PLACED', 12.6, -8.0, 'Mosque', 1000, 5000, 500, 250, 5500, 'XOF', now(), now())
            """, UUID.randomUUID(), UUID.randomUUID(), businessId, UUID.randomUUID());

        assertThatThrownBy(() -> deletionService.deleteOwnAccount(owner, PASSWORD))
            .isInstanceOf(ConflictException.class)
            .satisfies(failure -> assertThat(((ConflictException) failure).code()).isEqualTo("ACCOUNT_DELETION_BLOCKED_BUSINESS_ACTIVE_ORDERS"));
        assertThat(text("select status from vendormanagement.business where id = ?", businessId)).isEqualTo("ACTIVE");
    }
}
