package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TableOrderingIntegrationTests extends TableOrderTestBase {

    private static final String VISITS = "/api/v1/customer/table-visits";

    @Test
    void aCashOrderOpensTheVisitAndReachesTheRestaurantAtOnce() throws Exception {
        orderAt(table, client, riceOrder("CASH", 2)).andExpect(status().isCreated())
            .andExpect(jsonPath("$.tableNumber").value(6))
            .andExpect(jsonPath("$.restaurant.businessName").value("Chez Awa"))
            .andExpect(jsonPath("$.orders[0].status").value("PLACED"))
            .andExpect(jsonPath("$.orders[0].total.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.orders[0].lines[0].productName").value("Riz gras"))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(0));

        read("/api/v1/vendor/table-orders", owner).andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(1)))
            .andExpect(jsonPath("$[0].tableNumber").value(6))
            .andExpect(jsonPath("$[0].locationName").isNotEmpty())
            .andExpect(jsonPath("$[0].customer.name").value("Awa Traore"));
        read(VISITS + "/open", client).andExpect(jsonPath("$", hasSize(1)));
    }

    @Test
    void moreDishesAreANewOrderOfTheSameVisitEvenAfterPaying() throws Exception {
        var visit = visitWith("APP", 1);
        payInTheApp(lastOrderOf(visit), RICE);

        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isCreated())
            .andExpect(jsonPath("$.id").value(visit)).andExpect(jsonPath("$.orders", hasSize(2)));
        orderAt(table, client, riceOrder("CASH", 1)).andExpect(status().isCreated())
            .andExpect(jsonPath("$.id").value(visit)).andExpect(jsonPath("$.orders", hasSize(3)));
    }

    @Test
    void aRepeatedRequestPlacesOneOrderAndAChangedOneIsRefused() throws Exception {
        var request = UUID.randomUUID();
        var body = order("CASH", 1, RICE, request, rice);
        String visit = value(orderAt(table, client, body).andExpect(status().isCreated()), "$.id");

        orderAt(table, client, body).andExpect(status().isCreated()).andExpect(jsonPath("$.orders", hasSize(1)));
        add(visit, client, body).andExpect(status().isCreated()).andExpect(jsonPath("$.orders", hasSize(1)));
        add(visit, client, order("CASH", 2, RICE * 2, request, rice)).andExpect(status().isConflict());
    }

    @Test
    void twoCustomersOpeningOneTableAtOnceLeaveOneVisit() throws Exception {
        var clients = List.of(client, clientToken(seed.customer("Moussa Keita")));
        var bodies = List.of(riceOrder("CASH", 1), riceOrder("CASH", 1));

        var answers = atTheSameTime(2, index -> {
            try {
                return orderAt(table, clients.get(index), bodies.get(index));
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        });

        assertThat(answers).containsExactlyInAnyOrder(201, 409);
        read("/api/v1/vendor/locations/" + location + "/table-visits", owner).andExpect(jsonPath("$", hasSize(1)));
    }

    @Test
    void theSecondPersonToScanIsToldTheTableIsInUse() throws Exception {
        visitWith("CASH", 1);
        orderAt(table, clientToken(seed.customer("Moussa Keita")), riceOrder("CASH", 1))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_IN_USE"));
    }

    @Test
    void oneCustomerDoesNotHoldTwoTablesAtOneRestaurant() throws Exception {
        visitWith("CASH", 1);
        var other = seed.diningTable(business, location, 7, true);
        orderAt(other, client, riceOrder("CASH", 1))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_VISIT_ELSEWHERE"));
    }

    @Test
    void aTableWhoseOnlyOrderWasRefusedIsFreeForSomeoneElse() throws Exception {
        answer(lastOrderOf(visitWith("CASH", 1)), "reject").andExpect(status().isOk());

        orderAt(table, clientToken(seed.customer("Moussa Keita")), riceOrder("CASH", 1)).andExpect(status().isCreated());
    }

    @Test
    void aChangedPriceIsShownBeforeOrdering() throws Exception {
        seed.setProductPrice(rice, 3000);
        orderAt(table, client, riceOrder("CASH", 1)).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TOTAL_CHANGED"));
        read(VISITS + "/open", client).andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void aDishFromAnotherRestaurantOrNoLongerSoldIsRefused() throws Exception {
        var rival = seed.business("Chez Bakary", "ACTIVE");
        var foreign = seed.product(rival, seed.category("Autres", "ACTIVE"), "Tiep", RICE, "ACTIVE");
        orderAt(table, client, order("CASH", 1, RICE, UUID.randomUUID(), foreign)).andExpect(status().is4xxClientError());
        seed.setProductStatus(rice, "INACTIVE");
        orderAt(table, client, riceOrder("CASH", 1)).andExpect(status().is4xxClientError());
        read(VISITS + "/open", client).andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void atMostThreeCashOrdersWaitForAnAnswer() throws Exception {
        var visit = visitWith("CASH", 1);
        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isCreated());
        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isCreated());
        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_TOO_MANY_WAITING"));
    }

    @Test
    void theCustomerCancelsUntilTheRestaurantAccepts() throws Exception {
        var visit = visitWith("CASH", 1);
        post("/api/v1/customer/table-orders/" + lastOrderOf(visit) + "/cancel", client).andExpect(status().isOk())
            .andExpect(jsonPath("$.orders[0].status").value("CANCELLED"));

        var accepted = visitWith("CASH", 1);
        answer(lastOrderOf(accepted), "accept").andExpect(status().isOk());
        post("/api/v1/customer/table-orders/" + lastOrderOf(accepted) + "/cancel", client).andExpect(status().isConflict());
    }

    @Test
    void anotherCustomerNeitherReadsNorChangesAVisit() throws Exception {
        var visit = visitWith("CASH", 1);
        var order = lastOrderOf(visit);
        var stranger = clientToken(seed.customer("Moussa Keita"));

        read(VISITS + "/" + visit, stranger).andExpect(status().isNotFound());
        add(visit, stranger, riceOrder("CASH", 1)).andExpect(status().isNotFound());
        post("/api/v1/customer/table-orders/" + order + "/cancel", stranger).andExpect(status().isNotFound());
        post("/api/v1/customer/orders/" + order + "/payment", stranger).andExpect(status().isNotFound());
        mockMvc.perform(MockMvcRequestBuilders.get(VISITS + "/" + visit)).andExpect(status().isUnauthorized());
    }

    @Test
    void aRestaurantThatNeverTouchedTheSwitchTakesOrdersAtItsTables() throws Exception {
        var otherLocation = seed.location(business, "Hamdallaye", 12.64, -8.02, "OPEN", 5000);
        seed.hoursEveryDay(otherLocation, business, "00:00", "23:59");
        var settings = "/api/v1/vendor/locations/" + otherLocation + "/table-ordering";
        read(settings, owner).andExpect(jsonPath("$.enabled").value(false));
        var untouched = seed.diningTable(business, otherLocation, 1, true);

        read(settings, owner).andExpect(jsonPath("$.enabled").value(true));
        mockMvc.perform(MockMvcRequestBuilders.get("/api/v1/customer/storefront/tables/" + seed.tableCode(untouched)))
            .andExpect(jsonPath("$.takesOrders").value(true));
    }

    @Test
    void theRestaurantCanSwitchOrderingOff() throws Exception {
        var settings = "/api/v1/vendor/locations/" + location + "/table-ordering";
        read(settings, owner).andExpect(jsonPath("$.enabled").value(true));
        send(MockMvcRequestBuilders.put(settings), staffToken("STAFF"), "{\"enabled\":false}").andExpect(status().isForbidden());
        send(MockMvcRequestBuilders.put(settings), owner, "{\"enabled\":false}").andExpect(status().isOk());

        orderAt(table, client, riceOrder("CASH", 1)).andExpect(jsonPath("$.code").value("TABLE_ORDERING_OFF"));
        mockMvc.perform(MockMvcRequestBuilders.get("/api/v1/customer/storefront/tables/" + seed.tableCode(table)))
            .andExpect(jsonPath("$.takesOrders").value(false));
    }

    @Test
    void tableOrdersStayOutOfEveryDeliveryList() throws Exception {
        var order = lastOrderOf(visitWith("CASH", 1));
        serve(order);

        read("/api/v1/customer/orders", client).andExpect(jsonPath("$.items", hasSize(0)));
        read("/api/v1/customer/orders/" + order, client).andExpect(status().isNotFound());
        read("/api/v1/vendor/orders", owner).andExpect(jsonPath("$.items", hasSize(0)));
        read("/api/v1/vendor/orders/" + order, owner).andExpect(status().isNotFound());
        assertThat(seed.deliveryTasks()).isZero();
    }

    @Test
    void impossibleRequestsAreRefused() throws Exception {
        orderAt(table, client, riceOrder("CASH", 51)).andExpect(status().isBadRequest());
        orderAt(table, client, riceOrder("CARD", 1)).andExpect(status().isBadRequest());
        send(MockMvcRequestBuilders.post(VISITS), client,
            "{\"tableCode\":\"ffffffffffffffffffffffff\",\"partySize\":2,\"order\":" + riceOrder("CASH", 1) + "}")
            .andExpect(status().isNotFound());
    }
}
