package com.amansi.chat.interfaces;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.testsupport.DeliveryWorldTestBase;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.JsonNode;

import java.util.HashSet;
import java.util.Set;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

abstract class ChatTestBase extends DeliveryWorldTestBase {

    private final Set<String> strangers = new HashSet<>();

    protected String strangerCustomer() {
        return strangerCustomer(UUID.randomUUID());
    }

    protected String strangerCustomer(UUID accountId) {
        var stranger = bearer(accountId, ActorType.CUSTOMER);
        strangers.add(stranger);
        return stranger;
    }

    protected String base(String authorization) {
        if (authorization.equals(customer) || strangers.contains(authorization)) {
            return "/api/v1/customer/chat";
        }
        if (authorization.equals(rider)) {
            return "/api/v1/driver/chat";
        }
        return "/api/v1/vendor/chat";
    }

    protected ResultActions getAs(String authorization, String path) throws Exception {
        return mockMvc.perform(get(base(authorization) + path).header("Authorization", authorization));
    }

    protected ResultActions postAs(String authorization, String path, String body) throws Exception {
        return mockMvc.perform(jsonPost(base(authorization) + path, authorization, body));
    }

    protected JsonNode conversations(String authorization) throws Exception {
        return read(getAs(authorization, "/conversations"));
    }

    protected JsonNode conversationWith(String authorization, String counterpartRole) throws Exception {
        for (var conversation : conversations(authorization)) {
            if (conversation.get("counterpart").get("role").asText().equals(counterpartRole)
                    && !conversation.get("kind").asText().equals("SUPPORT")) {
                return conversation;
            }
        }
        throw new AssertionError("no " + counterpartRole + " conversation for this actor");
    }

    protected UUID supportConversationOf(String authorization) throws Exception {
        for (var conversation : conversations(authorization)) {
            if (conversation.get("kind").asText().equals("SUPPORT")) {
                return UUID.fromString(conversation.get("id").asText());
            }
        }
        throw new AssertionError("no support conversation");
    }

    protected String text(UUID clientMessageId, String body) {
        return "{\"clientMessageId\":\"%s\",\"kind\":\"TEXT\",\"body\":\"%s\"}".formatted(clientMessageId, body);
    }

    protected JsonNode send(String authorization, UUID conversationId, String body) throws Exception {
        return read(postAs(authorization, "/conversations/" + conversationId + "/messages", text(UUID.randomUUID(), body)));
    }
}
