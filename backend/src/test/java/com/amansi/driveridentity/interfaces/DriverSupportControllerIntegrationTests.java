package com.amansi.driveridentity.interfaces;

import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.AccountInbox;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@TestPropertySource(properties = {"amansi.support.phone=+22370000100", "amansi.support.emergency-phone=+22370000911"})
class DriverSupportControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String BASE = "/api/v1/driver/support";
    private static final String ADMIN = "/api/v1/admin/driver-support-requests";

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;
    @Autowired TokenService tokenService;
    @Autowired RoleRepository roleRepository;
    @Autowired AdminUserRepository adminUserRepository;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired AccountNotificationService notifications;
    @Autowired Clock clock;

    AdminTokens adminTokens;
    UUID driverId;
    String driver;

    @BeforeEach
    void setUp() {
        new StorefrontSeed(postgres.getJdbcUrl()).reset();
        adminTokens = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock);
        driverId = UUID.randomUUID();
        driver = bearer(driverId, ActorType.DRIVER);
    }

    private String bearer(UUID id, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(id, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private MockHttpServletRequestBuilder json(MockHttpServletRequestBuilder request, String token, String content) {
        return request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(content);
    }

    @Test
    void everyRouteNeedsADriverToken() throws Exception {
        for (var route : new MockHttpServletRequestBuilder[] {
                get(BASE + "/contacts"), get(BASE + "/requests"), post(BASE + "/requests")}) {
            mockMvc.perform(route).andExpect(status().isUnauthorized());
            mockMvc.perform(route.header("Authorization", bearer(UUID.randomUUID(), ActorType.CUSTOMER)))
                .andExpect(status().isUnauthorized());
        }
    }

    @Test
    void theContactsComeFromTheConfiguration() throws Exception {
        mockMvc.perform(get(BASE + "/contacts").header("Authorization", driver))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.supportPhone").value("+22370000100"))
            .andExpect(jsonPath("$.emergencyPhone").value("+22370000911"));
    }

    @Test
    void aDriverOpensARequestAndSeesItInTheirHistoryOnly() throws Exception {
        var delivery = UUID.randomUUID();

        mockMvc.perform(json(post(BASE + "/requests"), driver,
                "{\"category\":\"CUSTOMER_ISSUE\",\"deliveryId\":\"" + delivery + "\",\"message\":\"  Le client ne répond pas  \"}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.category").value("CUSTOMER_ISSUE"))
            .andExpect(jsonPath("$.status").value("OPEN"))
            .andExpect(jsonPath("$.message").value("Le client ne répond pas"))
            .andExpect(jsonPath("$.deliveryId").value(delivery.toString()));

        mockMvc.perform(get(BASE + "/requests").header("Authorization", driver))
            .andExpect(jsonPath("$.total").value(1)).andExpect(jsonPath("$.items", hasSize(1)));
        mockMvc.perform(get(BASE + "/requests").header("Authorization", bearer(UUID.randomUUID(), ActorType.DRIVER)))
            .andExpect(jsonPath("$.total").value(0));
    }

    @Test
    void aRequestNeedsACategoryAndAMessage() throws Exception {
        mockMvc.perform(json(post(BASE + "/requests"), driver, "{\"category\":\"OTHER\",\"message\":\"  \"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(post(BASE + "/requests"), driver, "{\"message\":\"Help\"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(post(BASE + "/requests"), driver, "{\"category\":\"NOPE\",\"message\":\"Help\"}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(json(post(BASE + "/requests"), driver,
                "{\"category\":\"OTHER\",\"message\":\"" + "x".repeat(1001) + "\"}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void anAdminListsAndResolvesRequestsOnlyOnce() throws Exception {
        var id = objectMapper.readTree(
            mockMvc.perform(json(post(BASE + "/requests"), driver, "{\"category\":\"ACCIDENT\",\"message\":\"Chute\"}"))
                .andReturn().getResponse().getContentAsString()).get("id").asString();
        var manager = adminTokens.bearerWith(Set.of(Permission.SUPPORT_READ, Permission.SUPPORT_MANAGE));
        var reader = adminTokens.bearerWith(Set.of(Permission.SUPPORT_READ));

        mockMvc.perform(get(ADMIN).param("status", "OPEN").header("Authorization", reader))
            .andExpect(status().isOk()).andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].category").value("ACCIDENT"));
        mockMvc.perform(post(ADMIN + "/" + id + "/resolve").header("Authorization", reader))
            .andExpect(status().isForbidden());
        mockMvc.perform(post(ADMIN + "/" + id + "/resolve").header("Authorization", manager))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("RESOLVED"));
        mockMvc.perform(post(ADMIN + "/" + id + "/resolve").header("Authorization", manager))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("SUPPORT_REQUEST_ALREADY_RESOLVED"));
        var inbox = new AccountInbox(notifications, driverId);
        inbox.whenAtLeast(1);
        assertThat(inbox.typesAfterAPause()).containsExactly(NotificationType.SUPPORT_REQUEST_RESOLVED);
        mockMvc.perform(get(ADMIN).param("status", "OPEN").header("Authorization", reader))
            .andExpect(jsonPath("$.total").value(0));
        mockMvc.perform(get(ADMIN).header("Authorization", driver)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ADMIN).header("Authorization", adminTokens.bearerWith(Set.of(Permission.ORDER_READ))))
            .andExpect(status().isForbidden());
    }
}
