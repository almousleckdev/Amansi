package com.amansi.cartordering;

import org.junit.jupiter.api.BeforeEach;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.time.Duration;
import java.util.List;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

public abstract class TableFriendsTestBase extends TableOrderTestBase {

    protected static final String VISITS = "/api/v1/customer/table-visits/";
    protected static final String VENDOR_VISITS = "/api/v1/vendor/table-visits/";

    protected String moussa;

    @BeforeEach
    void seedAFriend() {
        moussa = clientToken(seed.customer("Moussa Keita"));
    }

    protected ResultActions ask(String token) throws Exception {
        clock.advance(Duration.ofSeconds(1));
        return post("/api/v1/customer/tables/" + seed.tableCode(table) + "/join-requests", token);
    }

    protected String request(String token) throws Exception {
        return value(ask(token).andExpect(status().isCreated()), "$.id");
    }

    protected ResultActions answerAtTheTable(String visit, String request, String token, String answer) throws Exception {
        return post(VISITS + visit + "/join-requests/" + request + "/" + answer, token);
    }

    protected void joins(String visit, String token) throws Exception {
        answerAtTheTable(visit, request(token), client, "accept").andExpect(status().isOk());
    }

    protected String servedFor(String visit, String token, int quantity) throws Exception {
        List<String> ids = value(
            add(visit, token, riceOrder("CASH", quantity)).andExpect(status().isCreated()), "$.orders[*].id");
        serve(ids.getLast());
        return ids.getLast();
    }

    protected String visitWithMoussaServed() throws Exception {
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        joins(visit, moussa);
        servedFor(visit, moussa, 2);
        return visit;
    }

    protected ResultActions pay(String visit, String token, boolean wholeTable, long expected) throws Exception {
        return send(MockMvcRequestBuilders.post(VISITS + visit + "/payment"), token,
            "{\"wholeTable\":%s,\"expectedTotal\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"}}"
                .formatted(wholeTable, expected));
    }

    protected ResultActions askForCash(String visit, String token, boolean wholeTable) throws Exception {
        return send(MockMvcRequestBuilders.post(VISITS + visit + "/cash-request"), token,
            "{\"wholeTable\":%s}".formatted(wholeTable));
    }
}
