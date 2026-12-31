package com.amansi.vendormanagement.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SeedDataSource;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.testsupport.VendorRegistrationSteps;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.time.Duration;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(InMemoryDocumentStorageConfiguration.class)
class UnregisteredVendorAccountDeletionIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String DELETION = "/api/v1/vendor/auth/account/delete";
    private static final String PASSWORD_CHOICE = "/api/v1/vendor/auth/password/set";
    private static final String PHONE_NUMBER = "+22370000909";
    private static final String PASSWORD = "Mango#2026x";

    @Autowired MockMvc mockMvc;
    @Autowired RedisTemplate<String, String> redisTemplate;
    @Autowired CategoryQueryService categories;
    @Autowired TokenService tokens;

    private JdbcTemplate database;
    private VendorRegistrationSteps registration;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        new StorefrontSeed(postgres.getJdbcUrl()).reset();
        database = new JdbcTemplate(SeedDataSource.of(postgres.getJdbcUrl()));
        database.update("delete from vendormanagement.vendor_staff_account where phone_number = ?", PHONE_NUMBER);
        registration = new VendorRegistrationSteps(mockMvc, redisTemplate, categories);
    }

    private ResultActions send(String path, String access, String body) throws Exception {
        return mockMvc.perform(post(path).header("Authorization", "Bearer " + access)
            .contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private ResultActions delete(String access) throws Exception {
        return send(DELETION, access, "{}");
    }

    private ResultActions choosePassword(String access) throws Exception {
        return send(PASSWORD_CHOICE, access, "{\"password\":\"%s\"}".formatted(PASSWORD));
    }

    private ResultActions register(String access) throws Exception {
        return registration.register(access, PHONE_NUMBER, PASSWORD, "PHONE");
    }

    private UUID accountOf(String access) {
        return tokens.validateAccessToken(access, ActorType.VENDOR_STAFF, TokenPurpose.ONBOARDING).accountId();
    }

    private boolean isRemoved(UUID accountId) {
        return Boolean.TRUE.equals(database.queryForObject(
            "select removed from vendormanagement.vendor_staff_account where id = ?", Boolean.class, accountId));
    }

    private int restaurantsOf(UUID accountId) {
        return database.queryForObject(
            "select count(*) from vendormanagement.business where owner_staff_account_id = ?", Integer.class, accountId);
    }

    @Test
    void aPersonWithoutARestaurantDeletesTheirAccountAndTheNumberStartsAfresh() throws Exception {
        var access = registration.limitedAccess(PHONE_NUMBER);
        var accountId = accountOf(access);

        delete(access).andExpect(status().isNoContent());

        assertThat(isRemoved(accountId)).isTrue();
        assertThat(database.queryForObject(
            "select phone_number from vendormanagement.vendor_staff_account where id = ?", String.class, accountId))
            .startsWith("+999");
        assertThat(accountOf(registration.limitedAccess(PHONE_NUMBER))).isNotEqualTo(accountId);
    }

    @Test
    void theLimitedAccessOfADeletedAccountOpensNothing() throws Exception {
        var access = registration.limitedAccess(PHONE_NUMBER);
        var accountId = accountOf(access);
        delete(access).andExpect(status().isNoContent());

        register(access).andExpect(status().isUnauthorized());
        choosePassword(access).andExpect(status().isUnauthorized());
        delete(access).andExpect(status().isUnauthorized());

        assertThat(restaurantsOf(accountId)).isZero();
        assertThat(database.queryForObject(
            "select password_hash from vendormanagement.vendor_staff_account where id = ?", String.class, accountId))
            .isNull();
    }

    @Test
    void theLimitedAccessKeptFromBeforeTheRegistrationNeitherClosesTheRestaurantNorChangesThePassword() throws Exception {
        var access = registration.limitedAccess(PHONE_NUMBER);
        var session = register(access).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();

        send(DELETION, access, "{\"password\":\"%s\"}".formatted(PASSWORD))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("ACCOUNT_ALREADY_REGISTERED"));
        send(PASSWORD_CHOICE, access, "{\"password\":\"Another#2026\"}")
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("ACCOUNT_ALREADY_REGISTERED"));

        assertThat(isRemoved(accountOf(access))).isFalse();
        mockMvc.perform(get("/api/v1/vendor/staff/me")
            .header("Authorization", "Bearer " + JsonPath.read(session, "$.accessToken"))).andExpect(status().isOk());
        registration.postJson("/api/v1/vendor/auth/password/login",
            "{\"phoneNumber\":\"%s\",\"password\":\"%s\",\"device\":\"PHONE\"}".formatted(PHONE_NUMBER, PASSWORD))
            .andExpect(status().isOk());
    }

    @Test
    void aPasswordChosenBeforeRegisteringIsAskedAgain() throws Exception {
        var access = registration.limitedAccess(PHONE_NUMBER);
        choosePassword(access).andExpect(status().isNoContent());

        delete(access).andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.code").value("PASSWORD_CONFIRMATION_FAILED"));
        assertThat(isRemoved(accountOf(access))).isFalse();

        send(DELETION, access, "{\"password\":\"%s\"}".formatted(PASSWORD)).andExpect(status().isNoContent());
    }

    @Test
    void onlyTheLimitedAccessOfARestaurantAccountIsAccepted() throws Exception {
        var accountId = accountOf(registration.limitedAccess(PHONE_NUMBER));
        var lifetime = Duration.ofMinutes(5);

        mockMvc.perform(post(DELETION).contentType(MediaType.APPLICATION_JSON).content("{}"))
            .andExpect(status().isUnauthorized());
        for (var access : new String[] {
                tokens.issueAccessToken(accountId, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, lifetime),
                tokens.issueAccessToken(accountId, ActorType.DRIVER, TokenPurpose.ONBOARDING, lifetime),
                tokens.issueAccessToken(accountId, ActorType.CUSTOMER, TokenPurpose.ACCESS, lifetime)}) {
            delete(access).andExpect(status().isUnauthorized());
        }

        assertThat(isRemoved(accountId)).isFalse();
    }

    @Test
    void registeringAndDeletingAtTheSameMomentNeverLeavesARestaurantWithADeletedOwner() throws Exception {
        for (int round = 0; round < 10; round++) {
            var phoneNumber = "+223700019%02d".formatted(round);
            database.update("delete from vendormanagement.vendor_staff_account where phone_number = ?", phoneNumber);
            var access = registration.limitedAccess(phoneNumber);
            var start = new CountDownLatch(1);
            try (var pool = Executors.newFixedThreadPool(2)) {
                var registered = pool.submit(() -> {
                    start.await();
                    return registration.register(access, phoneNumber, PASSWORD, "PHONE").andReturn().getResponse().getStatus();
                });
                var deleted = pool.submit(() -> {
                    start.await();
                    return delete(access).andReturn().getResponse().getStatus();
                });
                start.countDown();

                var registeredWon = registered.get(30, TimeUnit.SECONDS) == 200;
                assertThat(deleted.get(30, TimeUnit.SECONDS) == 204).isNotEqualTo(registeredWon);
                assertThat(isRemoved(accountOf(access))).isNotEqualTo(registeredWon);
                assertThat(restaurantsOf(accountOf(access))).isEqualTo(registeredWon ? 1 : 0);
            }
        }
    }
}
