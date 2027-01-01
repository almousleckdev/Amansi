package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import com.amansi.cartordering.domain.CustomerOrderFactsReader;
import com.amansi.cartordering.domain.OrderBusinessActivityReader;
import com.amansi.cartordering.domain.OrderCustomerActivityReader;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.AdminTokens;
import org.awaitility.Awaitility;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.Duration;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TableEffectsIntegrationTests extends TableOrderTestBase {

    @Autowired
    OrderCustomerActivityReader customerActivity;

    @Autowired
    OrderBusinessActivityReader businessActivity;

    @Autowired
    CustomerOrderFactsReader orderFacts;

    @Autowired
    AdminUserRepository admins;

    @Autowired
    RoleRepository roles;

    @Autowired
    PasswordEncoder passwordEncoder;

    private void waitForNotification(String url, String token, String type) {
        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() ->
            read(url, token).andExpect(jsonPath("$.items[*].type", hasItem(type))));
    }

    private void restaurantIsTold(String type) {
        waitForNotification("/api/v1/vendor/notifications", owner, type);
    }

    private void customerIsTold(String type) {
        waitForNotification("/api/v1/customer/notifications", client, type);
    }

    @Test
    void theRestaurantAndTheCustomerAreToldOfEachStep() throws Exception {
        var visit = visitWith("CASH", 1);
        restaurantIsTold("NEW_TABLE_ORDER");
        serve(lastOrderOf(visit));
        customerIsTold("TABLE_ORDER_ACCEPTED");
        customerIsTold("TABLE_ORDER_SERVED");

        add(visit, client, riceOrder("CASH", 1));
        answer(lastOrderOf(visit), "reject");
        customerIsTold("TABLE_ORDER_REFUSED");

        add(visit, client, riceOrder("CASH", 1));
        post("/api/v1/customer/table-orders/" + lastOrderOf(visit) + "/cancel", client);
        restaurantIsTold("TABLE_ORDER_CANCELLED_BY_CUSTOMER");
    }

    @Test
    void anAppOrderAlertsTheRestaurantOnlyOncePaidAndTheRefundNamesTheVisit() throws Exception {
        var visit = visitWith("APP", 1);
        var order = lastOrderOf(visit);
        read("/api/v1/vendor/notifications", owner).andExpect(jsonPath("$.items", hasSize(0)));
        provider.refundsSucceedImmediately(true);

        payInTheApp(order, RICE);
        restaurantIsTold("NEW_TABLE_ORDER");
        read("/api/v1/vendor/notifications", owner).andExpect(jsonPath("$.items[*].type", not(hasItem("NEW_ORDER"))));
        answer(order, "reject");
        reconciler.runOnce();

        customerIsTold("ORDER_REFUNDED");
        read("/api/v1/customer/notifications", client).andExpect(content().string(containsString(visit)));
    }

    @Test
    void anOpenTableKeepsAccountsFromBeingDeletedUntilItIsFreed() throws Exception {
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        assertThat(customerActivity.hasOpenWork(customer)).isTrue();
        assertThat(businessActivity.hasOpenWork(business)).isTrue();

        collect(visit, owner, RICE, UUID.randomUUID()).andExpect(status().isOk());
        assertThat(businessActivity.hasOpenWork(business)).isTrue();
        post("/api/v1/vendor/table-visits/" + visit + "/free", owner).andExpect(status().isOk());

        assertThat(customerActivity.hasOpenWork(customer)).isFalse();
        assertThat(businessActivity.hasOpenWork(business)).isFalse();
    }

    @Test
    void aServedAndPaidTableOrderNeverCountsAsAFirstOrderOrTowardsAReward() throws Exception {
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        collect(visit, owner, RICE, UUID.randomUUID()).andExpect(status().isOk());

        assertThat(orderFacts.hasAnyOrder(customer)).isFalse();
        assertThat(orderFacts.earliestDelivered(customer, 0)).isEmpty();
        assertThat(orderFacts.lastDeliveredAt(customer)).isEmpty();
    }

    @Test
    void adminsSeeTableOrdersWithTheirMeansOfPaymentAndNeedThePermission() throws Exception {
        visitWith("CASH", 1);
        var url = "/api/v1/admin/table-orders";
        var adminTokens = new AdminTokens(roles, admins, passwordEncoder, tokens, clock);
        var admin = adminTokens.bearerWith(Set.of(Permission.ORDER_READ));

        read(url, admin).andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].tableNumber").value(6))
            .andExpect(jsonPath("$.items[0].order.payment").value("CASH"));
        read(url + "?payment=APP", admin).andExpect(jsonPath("$.items", hasSize(0)));
        read(url + "?search=awa", admin).andExpect(jsonPath("$.items", hasSize(1)));
        read("/api/v1/admin/orders", admin).andExpect(jsonPath("$.items", hasSize(0)));
        read(url, adminTokens.bearerWith(Set.of(Permission.FINANCE_READ))).andExpect(status().isForbidden());
        read(url, owner).andExpect(status().isUnauthorized());
    }
}
