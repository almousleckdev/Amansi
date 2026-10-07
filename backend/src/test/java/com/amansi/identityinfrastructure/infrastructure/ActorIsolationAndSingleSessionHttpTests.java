package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ActorIsolationAndSingleSessionHttpTests extends PostgresRedisIntegrationTest {

    private static final Map<ActorType, String> OWN_PATHS = Map.of(
        ActorType.CUSTOMER, "/api/v1/customer/notifications/unread-count",
        ActorType.DRIVER, "/api/v1/driver/notifications/unread-count",
        ActorType.VENDOR_STAFF, "/api/v1/vendor/notifications/unread-count",
        ActorType.PLATFORM_ADMIN, "/api/v1/admin/notifications/unread-count");

    private static final Map<ActorType, String> REFRESH_PATHS = Map.of(
        ActorType.CUSTOMER, "/api/v1/customer/auth/refresh",
        ActorType.DRIVER, "/api/v1/driver/auth/refresh",
        ActorType.VENDOR_STAFF, "/api/v1/vendor/auth/refresh",
        ActorType.PLATFORM_ADMIN, "/api/v1/admin/auth/refresh");

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;

    @Test
    void aSecondLoginOfTheSameCustomerRejectsTheFirstDevicesNextRequest() throws Exception {
        var accountId = UUID.randomUUID();
        var firstDevice = tokenService.issueTokenPair(accountId, ActorType.CUSTOMER).accessToken();
        mockMvc.perform(get(OWN_PATHS.get(ActorType.CUSTOMER)).header("Authorization", "Bearer " + firstDevice))
            .andExpect(status().isOk());

        var secondDevice = tokenService.issueTokenPair(accountId, ActorType.CUSTOMER).accessToken();

        mockMvc.perform(get(OWN_PATHS.get(ActorType.CUSTOMER)).header("Authorization", "Bearer " + firstDevice))
            .andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.code").value("SESSION_REPLACED"));
        mockMvc.perform(get(OWN_PATHS.get(ActorType.CUSTOMER)).header("Authorization", "Bearer " + secondDevice))
            .andExpect(status().isOk());
    }

    @Test
    void aSecondLoginOfTheSameDriverRejectsTheFirstDevicesNextRequest() throws Exception {
        var accountId = UUID.randomUUID();
        var firstDevice = tokenService.issueTokenPair(accountId, ActorType.DRIVER).accessToken();
        mockMvc.perform(get(OWN_PATHS.get(ActorType.DRIVER)).header("Authorization", "Bearer " + firstDevice))
            .andExpect(status().isOk());

        var secondDevice = tokenService.issueTokenPair(accountId, ActorType.DRIVER).accessToken();

        mockMvc.perform(get(OWN_PATHS.get(ActorType.DRIVER)).header("Authorization", "Bearer " + firstDevice))
            .andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.code").value("SESSION_REPLACED"));
        mockMvc.perform(get(OWN_PATHS.get(ActorType.DRIVER)).header("Authorization", "Bearer " + secondDevice))
            .andExpect(status().isOk());
    }

    @Test
    void logoutEndsTheSessionOnTheServer() throws Exception {
        var token = tokenService.issueTokenPair(UUID.randomUUID(), ActorType.CUSTOMER).accessToken();

        mockMvc.perform(post("/api/v1/customer/auth/logout").header("Authorization", "Bearer " + token))
            .andExpect(status().isNoContent());

        mockMvc.perform(get(OWN_PATHS.get(ActorType.CUSTOMER)).header("Authorization", "Bearer " + token))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void noActorTypeCanUseAnotherActorTypesEndpoints() throws Exception {
        for (var actor : ActorType.values()) {
            var token = tokenService.issueTokenPair(UUID.randomUUID(), actor).accessToken();
            for (var other : OWN_PATHS.entrySet()) {
                if (other.getKey() != actor) {
                    mockMvc.perform(get(other.getValue()).header("Authorization", "Bearer " + token))
                        .andExpect(status().isUnauthorized());
                }
            }
        }
    }

    @Test
    void noActorTypeCanRefreshWithAnotherActorTypesRefreshToken() {
        for (var actor : ActorType.values()) {
            var refreshToken = tokenService.issueTokenPair(UUID.randomUUID(), actor).refreshToken();
            for (var other : REFRESH_PATHS.keySet()) {
                if (other != actor) {
                    assertThatThrownBy(() -> tokenService.rotateRefreshToken(refreshToken, other))
                        .isInstanceOf(InvalidCredentialsException.class);
                }
            }
        }
    }
}
