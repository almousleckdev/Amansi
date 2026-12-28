package com.amansi.calls.interfaces;

import com.amansi.calls.CallTestBase;
import com.amansi.identityinfrastructure.domain.ActorType;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class CallAuthorizationIntegrationTests extends CallTestBase {

    @Autowired @Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc;

    @Test
    void beforePickupACallIsRefused() throws Exception {
        for (var side : new String[] {customer, rider}) {
            startAs(side, UUID.randomUUID()).andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("CHAT_BEFORE_PICKUP"));
        }
    }

    @Test
    void afterTheDeliveryACallIsRefusedAndTheHistoryStays() throws Exception {
        pickUp();
        act(customer, startedBy(customer), "hang-up");
        deliverWithTheRightCode();

        for (var side : new String[] {customer, rider}) {
            startAs(side, UUID.randomUUID()).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
            assertThat(history(side)).hasSize(1);
        }
    }

    @Test
    void aStrangerSeesNothing() throws Exception {
        pickUp();
        var callId = startedBy(customer);
        var stranger = bearer(UUID.randomUUID(), ActorType.CUSTOMER);

        view(stranger, callId.toString()).andExpect(status().isNotFound());
        view(stranger, "active").andExpect(status().isNoContent());
        for (var action : new String[] {"accept", "reject", "hang-up"}) {
            act(stranger, callId, action).andExpect(status().isNotFound());
        }
        startAs(stranger, UUID.randomUUID()).andExpect(status().isNotFound());
        view(customer, callId.toString()).andExpect(jsonPath("$.status").value("RINGING"));
        view(customer, UUID.randomUUID().toString()).andExpect(status().isNotFound());
    }

    @Test
    void otherKindsOfAccountsAreRefused() throws Exception {
        for (var path : new String[] {"/api/v1/customer/calls/active", "/api/v1/driver/calls/active"}) {
            mockMvc.perform(get(path).header("Authorization", vendor)).andExpect(status().isUnauthorized());
            mockMvc.perform(get(path)).andExpect(status().isUnauthorized());
        }
        mockMvc.perform(get("/api/v1/driver/calls/active").header("Authorization", customer)).andExpect(status().isUnauthorized());
    }

    @Test
    void theCallerCannotAnswerTheirOwnCall() throws Exception {
        pickUp();
        var callId = startedBy(customer);

        act(customer, callId, "accept").andExpect(status().isOk()).andExpect(jsonPath("$.status").value("RINGING"));
    }

    @Test
    void noAnswerContainsACompletePhoneNumber() throws Exception {
        pickUp();
        var recipient = adminJdbc.queryForObject(
            "select delivery_recipient_phone from cartordering.orders where id = ?", String.class, orderId);
        var riderPhone = accounts.findById(riderId).orElseThrow().phoneNumber().value();

        var seenByCustomer = startAs(customer, UUID.randomUUID()).andReturn().getResponse().getContentAsString();
        var seenByRider = view(rider, "active").andReturn().getResponse().getContentAsString();

        assertThat(recipient).isNotBlank();
        assertThat(seenByCustomer + seenByRider)
            .doesNotContain(recipient, riderPhone, "+223")
            .doesNotContain(recipient.replace("+223", ""), riderPhone.replace("+223", ""))
            .doesNotContainPattern("[pP]hone[A-Za-z]*\":\"[^\"]*\\d{3}");
    }
}
