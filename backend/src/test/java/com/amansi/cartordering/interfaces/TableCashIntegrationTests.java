package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import com.amansi.identityinfrastructure.domain.ActorType;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TableCashIntegrationTests extends TableOrderTestBase {

    private static final String VISITS = "/api/v1/vendor/table-visits/";

    private String servedVisit(int quantity) throws Exception {
        var visit = visitWith("CASH", quantity);
        serve(lastOrderOf(visit));
        return visit;
    }

    @Test
    void theExactAmountIsCollectedOnceThenTheTableIsFreed() throws Exception {
        var visit = servedVisit(2);
        var request = UUID.randomUUID();
        post(VISITS + visit + "/free", owner).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_CASH_DUE"));

        collect(visit, owner, 5000, request).andExpect(status().isOk())
            .andExpect(jsonPath("$.amount.amountMinorUnits").value(5000));
        collect(visit, owner, 5000, request).andExpect(status().isOk());
        collect(visit, owner, 5000, UUID.randomUUID()).andExpect(status().isConflict());

        read(VISITS + visit, owner).andExpect(jsonPath("$.cash", hasSize(1)))
            .andExpect(jsonPath("$.paid.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(0));
        post(VISITS + visit + "/free", owner).andExpect(status().isOk()).andExpect(jsonPath("$.outcome").value("SETTLED"));
        orderAt(table, clientToken(seed.customer("Moussa Keita")), riceOrder("CASH", 1)).andExpect(status().isCreated());
    }

    @Test
    void theCashGivenOnlyGivesTheChange() throws Exception {
        var visit = servedVisit(1);
        var body = "{\"amount\":{\"amountMinorUnits\":2500,\"currency\":\"XOF\"},"
            + "\"tendered\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"},\"requestId\":\"" + UUID.randomUUID() + "\"}";
        send(MockMvcRequestBuilders.post(VISITS + visit + "/cash"), owner, body.formatted(2000))
            .andExpect(jsonPath("$.code").value("CASH_NOT_ENOUGH"));
        send(MockMvcRequestBuilders.post(VISITS + visit + "/cash"), owner, body.formatted(5000)).andExpect(status().isOk())
            .andExpect(jsonPath("$.amount.amountMinorUnits").value(2500))
            .andExpect(jsonPath("$.change.amountMinorUnits").value(2500));
    }

    @Test
    void twoStaffCollectingAtOnceRecordTheCashOnce() throws Exception {
        var visit = servedVisit(1);
        var manager = staffToken("MANAGER");

        var answers = atTheSameTime(2, index -> {
            try {
                return collect(visit, index == 0 ? owner : manager, 2500, UUID.randomUUID());
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        });

        assertThat(answers).containsExactlyInAnyOrder(200, 409);
        read(VISITS + visit, owner).andExpect(jsonPath("$.cash", hasSize(1)));
    }

    @Test
    void anOrderAcceptedMeanwhileChangesTheAmountDue() throws Exception {
        var visit = servedVisit(1);
        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isCreated());
        serve(lastOrderOf(visit));

        collect(visit, owner, 2500, UUID.randomUUID()).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CASH_DUE_CHANGED")).andExpect(jsonPath("$.due").value(5000));
        collect(visit, owner, 5000, UUID.randomUUID()).andExpect(status().isOk());
    }

    @Test
    void aMistakeIsCorrectedWithAReasonUntilTheTableIsFreed() throws Exception {
        var visit = servedVisit(1);
        String collection = value(collect(visit, owner, 2500, UUID.randomUUID()), "$.id");
        var reverse = VISITS + visit + "/cash/" + collection + "/reverse";

        post(reverse, owner).andExpect(status().isBadRequest());
        send(MockMvcRequestBuilders.post(reverse), owner, "{\"reason\":\"Mauvaise table\"}").andExpect(status().isOk())
            .andExpect(jsonPath("$.reversalReason").value("Mauvaise table"));
        read(VISITS + visit, owner).andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(2500));

        String again = value(collect(visit, owner, 2500, UUID.randomUUID()).andExpect(status().isOk()), "$.id");
        post(VISITS + visit + "/free", owner).andExpect(status().isOk());
        send(MockMvcRequestBuilders.post(VISITS + visit + "/cash/" + again + "/reverse"), owner, "{\"reason\":\"Erreur\"}")
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_VISIT_CLOSED"));
    }

    @Test
    void staffCollectOnlyOnceTheOwnerAllowsIt() throws Exception {
        var visit = servedVisit(1);
        var staff = staffToken("STAFF");
        collect(visit, staff, 2500, UUID.randomUUID()).andExpect(status().isForbidden());
        read("/api/v1/vendor/staff/me", staff).andExpect(jsonPath("$.permissions", not(hasItem("CASH_COLLECT"))));

        var allow = "{\"staffMayCollect\":true}";
        send(MockMvcRequestBuilders.put("/api/v1/vendor/cash-policy"), staffToken("MANAGER"), allow)
            .andExpect(status().isForbidden());
        send(MockMvcRequestBuilders.put("/api/v1/vendor/cash-policy"), owner, allow).andExpect(status().isOk());

        read("/api/v1/vendor/staff/me", staff).andExpect(jsonPath("$.permissions", hasItem("CASH_COLLECT")));
        collect(visit, staff, 2500, UUID.randomUUID()).andExpect(status().isOk());
    }

    @Test
    void leavingWithoutPayingIsRecordedWithItsReasonByAManager() throws Exception {
        var visit = servedVisit(2);
        var left = VISITS + visit + "/left-unpaid";
        var reason = "{\"reason\":\"Parti sans payer\"}";
        send(MockMvcRequestBuilders.post(left), staffToken("STAFF"), reason).andExpect(status().isForbidden());
        post(left, owner).andExpect(status().isBadRequest());
        send(MockMvcRequestBuilders.post(left), staffToken("MANAGER"), reason).andExpect(status().isOk())
            .andExpect(jsonPath("$.outcome").value("LEFT_UNPAID")).andExpect(jsonPath("$.unpaidMinorUnits").value(5000));

        read("/api/v1/vendor/table-visits/closed?outcome=LEFT_UNPAID", owner)
            .andExpect(jsonPath("$.items[0].closeReason").value("Parti sans payer"));
        read("/api/v1/vendor/finance/cash?from=2026-09-26&to=2026-09-26", owner)
            .andExpect(jsonPath("$.visitsLeftUnpaid").value(1)).andExpect(jsonPath("$.leftUnpaid").value(5000));
    }

    @Test
    void aTableIsNotFreedWhileAnOrderWaitsOrAPaymentIsUnderWay() throws Exception {
        var visit = visitWith("CASH", 1);
        post(VISITS + visit + "/free", owner).andExpect(jsonPath("$.code").value("TABLE_ORDER_IN_PROGRESS"));
        answer(lastOrderOf(visit), "reject").andExpect(status().isOk());
        add(visit, client, riceOrder("APP", 1)).andExpect(status().isCreated());
        post(VISITS + visit + "/free", owner).andExpect(jsonPath("$.code").value("TABLE_PAYMENT_IN_PROGRESS"));
    }

    @Test
    void aTableInUseIsNotSwitchedOffAndAnotherRestaurantSeesNothing() throws Exception {
        var visit = servedVisit(1);
        var order = lastOrderOf(visit);
        post("/api/v1/vendor/locations/" + location + "/tables/" + table + "/switch-off", owner)
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_IN_USE"));

        var rival = token(seed.staffAccount(seed.business("Chez Bakary", "ACTIVE"), "OWNER"), ActorType.VENDOR_STAFF);
        read(VISITS + visit, rival).andExpect(status().isNotFound());
        read("/api/v1/vendor/locations/" + location + "/table-visits", rival)
            .andExpect(content().string(not(containsString(visit))));
        read("/api/v1/vendor/table-orders", rival).andExpect(jsonPath("$", hasSize(0)));
        collect(visit, rival, 2500, UUID.randomUUID()).andExpect(status().isNotFound());
        post("/api/v1/vendor/table-orders/" + order + "/serve", rival).andExpect(status().isNotFound());
        post(VISITS + visit + "/free", rival).andExpect(status().isNotFound());
    }

    @Test
    void anOrderWhoseCashWasReceivedCanNoLongerBeCancelled() throws Exception {
        var visit = visitWith("CASH", 1);
        var order = lastOrderOf(visit);
        answer(order, "accept").andExpect(status().isOk());
        collect(visit, owner, 2500, UUID.randomUUID()).andExpect(status().isOk());
        answer(order, "cancel").andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CASH_ALREADY_COLLECTED"));
    }
}
