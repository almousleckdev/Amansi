package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.TableFriendsTestBase;
import com.amansi.identityinfrastructure.domain.ActorType;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TableFriendsIntegrationTests extends TableFriendsTestBase {

    private ResultActions seat(String token) throws Exception {
        return read("/api/v1/customer/tables/" + seed.tableCode(table) + "/seat", token);
    }

    @Test
    void theTableSaysWhetherItIsFreeMineOrInUse() throws Exception {
        seat(client).andExpect(jsonPath("$.state").value("FREE"));
        var visit = visitWith("CASH", 1);
        seat(client).andExpect(jsonPath("$.state").value("YOURS")).andExpect(jsonPath("$.visitId").value(visit));
        seat(moussa).andExpect(jsonPath("$.state").value("IN_USE")).andExpect(jsonPath("$.visitId").value(nullValue()));
        ask(moussa).andExpect(status().isCreated()).andExpect(jsonPath("$.visitId").value(nullValue()));
        seat(moussa).andExpect(jsonPath("$.request.status").value("WAITING"));
    }

    @Test
    void aFriendReadsNothingBeforeBeingWelcomedThenSeesEveryonesDishesWithFirstNames() throws Exception {
        var visit = visitWith("CASH", 1);
        var request = request(moussa);
        read(VISITS + visit, moussa).andExpect(status().isNotFound());
        add(visit, moussa, riceOrder("CASH", 1)).andExpect(status().isNotFound());
        read(VISITS + visit, client).andExpect(jsonPath("$.waiting[0].name").value("Moussa"));

        answerAtTheTable(visit, request, client, "accept").andExpect(status().isOk())
            .andExpect(jsonPath("$.people[*].name", contains("Awa", "Moussa")))
            .andExpect(jsonPath("$.waiting", hasSize(0)));

        read("/api/v1/customer/table-join-requests/" + request, moussa)
            .andExpect(jsonPath("$.status").value("ACCEPTED")).andExpect(jsonPath("$.visitId").value(visit));
        add(visit, moussa, riceOrder("CASH", 2)).andExpect(status().isCreated())
            .andExpect(jsonPath("$.orders", hasSize(2)))
            .andExpect(jsonPath("$.people[1].me").value(true)).andExpect(jsonPath("$.people[1].dishes").value(2));
        read(VISITS + "open", moussa).andExpect(jsonPath("$[0].id").value(visit));
        read(VENDOR_VISITS + visit, owner).andExpect(jsonPath("$.people[1].name").value("Moussa Keita"));
    }

    @Test
    void aFriendNeitherCancelsNorPaysTheOrderOfSomeoneElse() throws Exception {
        var visit = visitWith("CASH", 1);
        joins(visit, moussa);
        var order = lastOrderOf(visit);
        post("/api/v1/customer/table-orders/" + order + "/cancel", moussa).andExpect(status().isNotFound());
        add(visit, client, riceOrder("APP", 1)).andExpect(status().isCreated());
        post("/api/v1/customer/orders/" + lastOrderOf(visit) + "/payment", moussa).andExpect(status().is4xxClientError());
    }

    @Test
    void theRestaurantCanWelcomeAndOnlyItsOwnStaffCan() throws Exception {
        var visit = visitWith("CASH", 1);
        var request = request(moussa);
        var url = VENDOR_VISITS + visit + "/join-requests/" + request + "/accept";
        var rival = token(seed.staffAccount(seed.business("Chez Bakary", "ACTIVE"), "OWNER"), ActorType.VENDOR_STAFF);
        post(url, rival).andExpect(status().isNotFound());
        post(url, owner).andExpect(status().isOk()).andExpect(jsonPath("$.people", hasSize(2)));
    }

    @Test
    void nobodyOutsideTheTableAnswersARequest() throws Exception {
        var visit = visitWith("CASH", 1);
        var request = request(moussa);
        answerAtTheTable(visit, request, moussa, "accept").andExpect(status().isNotFound());
        answerAtTheTable(visit, request, clientToken(seed.customer("Issa")), "accept").andExpect(status().isNotFound());
    }

    @Test
    void twoPeopleWelcomingAtOnceSeatTheFriendOnce() throws Exception {
        var visit = visitWith("CASH", 1);
        var request = request(moussa);
        var answers = atTheSameTime(2, index -> {
            try {
                return index == 0 ? answerAtTheTable(visit, request, client, "accept")
                    : post(VENDOR_VISITS + visit + "/join-requests/" + request + "/accept", owner);
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        });
        assertThat(answers).containsExactly(200, 200);
        read(VISITS + visit, client).andExpect(jsonPath("$.people", hasSize(2)));
    }

    @Test
    void aRequestEndsAfterFiveMinutesAndCanBeMadeAgain() throws Exception {
        var visit = visitWith("CASH", 1);
        var request = request(moussa);
        clock.advance(Duration.ofMinutes(5));
        answerAtTheTable(visit, request, client, "accept").andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_JOIN_OVER"));
        assertThat(request(moussa)).isNotEqualTo(request);
    }

    @Test
    void askingTwiceIsOneRequestAndTwoRefusalsAreTheLast() throws Exception {
        var visit = visitWith("CASH", 1);
        var first = request(moussa);
        assertThat(request(moussa)).isEqualTo(first);
        answerAtTheTable(visit, first, client, "refuse").andExpect(status().isOk());
        answerAtTheTable(visit, request(moussa), client, "refuse").andExpect(status().isOk());
        ask(moussa).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_JOIN_REFUSED"));
        read(VISITS + visit, moussa).andExpect(status().isNotFound());
    }

    @Test
    void joiningAFreedTableIsRefused() throws Exception {
        var visit = visitWith("CASH", 1);
        var request = request(moussa);
        answer(lastOrderOf(visit), "reject").andExpect(status().isOk());
        post(VENDOR_VISITS + visit + "/free", owner).andExpect(status().isOk());
        answerAtTheTable(visit, request, client, "accept").andExpect(status().isConflict());
        ask(moussa).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_IS_FREE"));
    }

    @Test
    void someoneAtAnotherTableOfTheRestaurantCannotJoin() throws Exception {
        visitWith("CASH", 1);
        orderAt(seed.diningTable(business, location, 7, true), moussa, riceOrder("CASH", 1)).andExpect(status().isCreated());
        ask(moussa).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_VISIT_ELSEWHERE"));
    }

    @Test
    void theTwentyFirstPersonIsRefused() throws Exception {
        var visit = visitWith("CASH", 1);
        for (int guest = 2; guest <= 20; guest++) {
            joins(visit, clientToken(seed.customer("Invite " + guest)));
        }
        read(VISITS + visit, client).andExpect(jsonPath("$.partySize").value(20));
        answerAtTheTable(visit, request(moussa), client, "accept").andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_FULL"));
        read(VISITS + visit, client).andExpect(jsonPath("$.people", hasSize(20)));
    }

    @Test
    void leavingNeedsNothingInTheKitchenAndNothingDue() throws Exception {
        var visit = visitWith("CASH", 1);
        joins(visit, moussa);
        add(visit, moussa, riceOrder("CASH", 1)).andExpect(status().isCreated());
        post(VISITS + visit + "/leave", moussa).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_ORDER_IN_PROGRESS"));
        List<String> ids = value(read(VISITS + visit, moussa), "$.orders[*].id");
        serve(ids.getLast());
        post(VISITS + visit + "/leave", moussa).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_CASH_DUE"));
        payInTheApp(value(pay(visit, moussa, false, RICE), "$.openPayment.id"), moussa, RICE);

        post(VISITS + visit + "/leave", moussa).andExpect(status().isNoContent());

        read(VISITS + visit, moussa).andExpect(status().isOk())
            .andExpect(jsonPath("$.orders", hasSize(1))).andExpect(jsonPath("$.people", hasSize(1)));
        read(VISITS + "open", moussa).andExpect(jsonPath("$", hasSize(0)));
        add(visit, moussa, riceOrder("CASH", 1)).andExpect(status().isNotFound());
    }

    @Test
    void someoneWhoLeftWithoutOrderingReadsNothingAndMayComeBack() throws Exception {
        var visit = visitWith("CASH", 1);
        joins(visit, moussa);
        String person = value(read(VENDOR_VISITS + visit, owner), "$.people[1].id");
        post(VENDOR_VISITS + visit + "/people/" + person + "/remove", owner).andExpect(status().isOk())
            .andExpect(jsonPath("$.people", hasSize(1)));
        read(VISITS + visit, moussa).andExpect(status().isNotFound());
        joins(visit, moussa);
        read(VISITS + visit, moussa).andExpect(status().isOk());
    }

    @Test
    void onePersonPaysTheirOwnDishesWhileTheKitchenStillCooksForTheOther() throws Exception {
        var visit = visitWith("CASH", 1);
        joins(visit, moussa);
        servedFor(visit, moussa, 2);
        answer(lastOrderOfClient(visit), "accept").andExpect(status().isOk());

        pay(visit, moussa, true, 7500).andExpect(status().isConflict());
        String bill = value(pay(visit, moussa, false, 5000).andExpect(status().isOk()), "$.openPayment.id");
        read(VISITS + visit, client).andExpect(jsonPath("$.openPayment.mine").value(false))
            .andExpect(jsonPath("$.openPayment.payer").isNotEmpty());
        payInTheApp(bill, moussa, 5000);

        read(VISITS + visit, moussa).andExpect(jsonPath("$.people[1].paid.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.people[1].dueInCash.amountMinorUnits").value(0))
            .andExpect(jsonPath("$.people[0].dueInCash.amountMinorUnits").value(2500));
    }

    private String lastOrderOfClient(String visit) throws Exception {
        List<String> ids = value(read(VISITS + visit, client), "$.orders[*].id");
        return ids.getFirst();
    }

    @Test
    void onePersonPaysForEveryoneAndTheOrdersNameThePayer() throws Exception {
        var visit = visitWithMoussaServed();
        pay(visit, client, false, 7500).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TOTAL_CHANGED"));
        payInTheApp(value(pay(visit, client, true, 7500).andExpect(status().isOk()), "$.openPayment.id"), client, 7500);

        String payer = value(read(VISITS + visit, moussa), "$.people[0].id");
        read(VISITS + visit, moussa).andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(0))
            .andExpect(jsonPath("$.orders[*].paidBy", contains(payer, payer)));
        post(VENDOR_VISITS + visit + "/free", owner).andExpect(status().isOk());
        read(VISITS + visit, moussa).andExpect(status().isOk()).andExpect(jsonPath("$.orders", hasSize(2)));
    }

    @Test
    void twoPeoplePayingAtOnceLeaveOnePayment() throws Exception {
        var visit = visitWithMoussaServed();
        var payers = List.of(client, moussa);
        var answers = atTheSameTime(2, index -> {
            try {
                return pay(visit, payers.get(index), index == 0, index == 0 ? 7500 : 5000);
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        });
        assertThat(answers).containsExactlyInAnyOrder(200, 409);
    }

    @Test
    void aFriendNeitherPaysNorStopsThePaymentOfSomeoneElse() throws Exception {
        var visit = visitWithMoussaServed();
        String bill = value(pay(visit, client, true, 7500).andExpect(status().isOk()), "$.openPayment.id");
        post("/api/v1/customer/orders/" + bill + "/payment", moussa).andExpect(status().is4xxClientError());
        post(VISITS + visit + "/payment/cancel", moussa).andExpect(status().isOk())
            .andExpect(jsonPath("$.openPayment.id").value(bill));
        askForCash(visit, moussa, false).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_PAYMENT_IN_PROGRESS"));
    }

    @Test
    void cashForOnePersonLeavesThePaymentOfTheOther() throws Exception {
        var visit = visitWithMoussaServed();
        askForCash(visit, moussa, false).andExpect(status().isOk());
        String bill = value(pay(visit, client, false, 2500).andExpect(status().isOk()), "$.openPayment.id");
        String person = value(read(VENDOR_VISITS + visit, owner)
            .andExpect(jsonPath("$.people[1].cashAskedAt").isNotEmpty())
            .andExpect(jsonPath("$.people[1].dueInCash.amountMinorUnits").value(5000)), "$.people[1].id");

        collectFrom(visit, person, 7500).andExpect(status().isConflict());
        collectFrom(visit, person, 5000).andExpect(status().isOk());

        read(VISITS + visit, client).andExpect(jsonPath("$.openPayment.id").value(bill))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(2500));
        payInTheApp(bill, client, 2500);
        post(VENDOR_VISITS + visit + "/free", owner).andExpect(status().isOk());
    }

    private ResultActions collectFrom(String visit, String person, long amount) throws Exception {
        return send(MockMvcRequestBuilders.post(VENDOR_VISITS + visit + "/cash"), owner,
            "{\"amount\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"},\"requestId\":\"%s\",\"personId\":\"%s\"}"
                .formatted(amount, UUID.randomUUID(), person));
    }

    @Test
    void anOrderAddedDuringAWholeTablePaymentStaysDue() throws Exception {
        var visit = visitWithMoussaServed();
        String bill = value(pay(visit, client, true, 7500).andExpect(status().isOk()), "$.openPayment.id");
        servedFor(visit, moussa, 1);
        payInTheApp(bill, client, 7500);
        read(VISITS + visit, moussa).andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(2500));
    }

    @Test
    void theWaitingCashOrdersAreCountedForTheWholeTable() throws Exception {
        var visit = visitWith("CASH", 1);
        joins(visit, moussa);
        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isCreated());
        add(visit, moussa, riceOrder("CASH", 1)).andExpect(status().isCreated());
        add(visit, moussa, riceOrder("CASH", 1)).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_TOO_MANY_WAITING"));
    }

    @Test
    void theTableAndTheRestaurantHearTheRequestAndTheFriendHearsTheAnswer() throws Exception {
        var visit = visitWith("CASH", 1);
        answerAtTheTable(visit, request(moussa), client, "refuse").andExpect(status().isOk());
        joins(visit, moussa);
        restaurantIsTold("TABLE_JOIN_ASKED", 2);
        customerIsTold(client, "TABLE_JOIN_ASKED", 2);
        customerIsTold(moussa, "TABLE_JOIN_REFUSED", 1);
        customerIsTold(moussa, "TABLE_JOIN_ACCEPTED", 1);
    }
}
