package com.amansi.paymentscommission.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class PaymentConfigurationServiceTests extends PostgresIntegrationTest {

    @Autowired
    PaymentConfigurationService configuration;

    @AfterEach
    void clear() {
        AdminActorContext.clear();
    }

    @Test
    void reportsStripeAndWhichSecretsAreSetWithoutRevealingThem() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.FINANCE_READ)));

        var status = configuration.status();

        assertThat(status.provider()).isEqualTo("STRIPE");
        assertThat(status.webhookPath()).isEqualTo("/api/v1/payments/webhooks/stripe");
        assertThat(status.currency()).isEqualTo("XOF");
        assertThat(status.toString()).doesNotContain("sk_");
    }

    @Test
    void anAdminWithoutFinanceAccessCannotSeeIt() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of()));

        assertThatThrownBy(() -> configuration.status()).isInstanceOf(AuthorizationDeniedException.class);
    }
}
