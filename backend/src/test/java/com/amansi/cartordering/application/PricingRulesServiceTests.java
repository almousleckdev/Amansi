package com.amansi.cartordering.application;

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
class PricingRulesServiceTests extends PostgresIntegrationTest {

    @Autowired
    PricingRulesService rules;

    @AfterEach
    void clear() {
        AdminActorContext.clear();
    }

    @Test
    void showsTheRulesThatPriceEveryOrder() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.FINANCE_READ)));

        var current = rules.current();

        assertThat(current.commissionBasisPoints()).isEqualTo(1500);
        assertThat(current.minimumOrder()).isEqualTo(5000);
        assertThat(current.deliveryFees().maxDeliveryMetersExclusive()).isEqualTo(16000);
        assertThat(current.deliveryFees().tiers()).hasSize(2);
    }

    @Test
    void anAdminWithoutFinanceAccessCannotSeeThem() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of()));

        assertThatThrownBy(() -> rules.current()).isInstanceOf(AuthorizationDeniedException.class);
    }
}
