package com.amansi.notifications.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationRepository;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CustomerNotificationClearIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String BASE = "/api/v1/customer/notifications";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokens;
    @Autowired NotificationRepository notifications;

    private final UUID customer = UUID.randomUUID();
    private final UUID other = UUID.randomUUID();

    @Test
    void clearingRemovesOnlyTheCustomersOwnNotifications() throws Exception {
        told(customer);
        told(customer);
        told(other);

        mockMvc.perform(delete(BASE).header("Authorization", bearer(customer, ActorType.CUSTOMER)))
            .andExpect(status().isNoContent());

        expectTotal(customer, 0);
        expectTotal(other, 1);
        mockMvc.perform(get(BASE + "/unread-count").header("Authorization", bearer(customer, ActorType.CUSTOMER)))
            .andExpect(jsonPath("$.unread").value(0));
    }

    @Test
    void clearingAnEmptyListIsFine() throws Exception {
        mockMvc.perform(delete(BASE).header("Authorization", bearer(customer, ActorType.CUSTOMER)))
            .andExpect(status().isNoContent());
    }

    @Test
    void onlyASignedInCustomerCanClear() throws Exception {
        told(customer);

        mockMvc.perform(delete(BASE)).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(BASE).header("Authorization", bearer(customer, ActorType.DRIVER)))
            .andExpect(status().isUnauthorized());

        expectTotal(customer, 1);
    }

    private void told(UUID account) {
        notifications.insert(
            Notification.create(account, NotificationType.REFERRAL_UNLOCKED, Map.of(), Instant.now()));
    }

    private void expectTotal(UUID account, int total) throws Exception {
        mockMvc.perform(get(BASE).header("Authorization", bearer(account, ActorType.CUSTOMER)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(total));
    }

    private String bearer(UUID account, ActorType actor) {
        return "Bearer " + tokens.issueAccessToken(account, actor, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }
}
