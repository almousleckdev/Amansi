package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.TableFriendsTestBase;
import com.amansi.identityinfrastructure.domain.ActorType;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.time.Duration;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TableCallIntegrationTests extends TableFriendsTestBase {

    private ResultActions call(String visit, String token) throws Exception {
        return send(MockMvcRequestBuilders.post(VISITS + visit + "/calls"), token, "{\"reason\":\"WATER_OR_CUTLERY\"}");
    }

    @Test
    void theRestaurantSeesTheCallAndTheCustomerKnowsTheWaiterIsComing() throws Exception {
        var visit = visitWith("CASH", 1);
        call(visit, client).andExpect(status().isOk()).andExpect(jsonPath("$.call.answeredAt").isEmpty());
        call(visit, client).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_ALREADY_CALLED"));
        String id = value(read(VENDOR_VISITS + visit, owner)
            .andExpect(jsonPath("$.call.reason").value("WATER_OR_CUTLERY")), "$.call.id");

        post(VENDOR_VISITS + visit + "/calls/" + id + "/answer", owner).andExpect(status().isOk());
        post(VENDOR_VISITS + visit + "/calls/" + id + "/answer", owner).andExpect(status().isOk());

        restaurantIsTold("TABLE_WAITER_CALLED", 1);
        customerIsTold(client, "TABLE_WAITER_COMING", 1);
        read(VISITS + visit, client).andExpect(jsonPath("$.call.answeredAt").isNotEmpty());
        call(visit, client).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_WAITER_COMING"));
        clock.advance(Duration.ofMinutes(2));
        call(visit, client).andExpect(status().isOk());
    }

    @Test
    void onlySomeoneAtTheTableCallsAndOnlyOnceAnOrderReachedTheRestaurant() throws Exception {
        var visit = visitWith("APP", 1);
        call(visit, client).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_CALL_TOO_EARLY"));
        payInTheApp(lastOrderOf(visit), RICE);
        call(visit, moussa).andExpect(status().isNotFound());
        call(visit, client).andExpect(status().isOk());
    }

    @Test
    void anotherRestaurantNeitherSeesNorAnswersTheCall() throws Exception {
        var visit = visitWith("CASH", 1);
        String id = value(call(visit, client).andExpect(status().isOk()), "$.call.id");
        var rival = token(seed.staffAccount(seed.business("Chez Bakary", "ACTIVE"), "OWNER"), ActorType.VENDOR_STAFF);
        post(VENDOR_VISITS + visit + "/calls/" + id + "/answer", rival).andExpect(status().isNotFound());
    }
}
