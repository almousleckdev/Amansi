package com.amansi.chat.interfaces;

import com.amansi.platformadmin.domain.Permission;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import tools.jackson.databind.JsonNode;

import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatSupportIntegrationTests extends ChatTestBase {

    @Autowired @Qualifier("adminJdbcTemplate") JdbcTemplate jdbc;

    private JsonNode adminGet(String admin, String path) throws Exception {
        return objectMapper.readTree(mockMvc.perform(get("/api/v1/admin/chat" + path).header("Authorization", admin))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString());
    }

    private String reader() {
        return adminBearer(Set.of(Permission.SUPPORT_READ));
    }

    private String agent() {
        return adminBearer(Set.of(Permission.SUPPORT_READ, Permission.SUPPORT_MANAGE));
    }

    @Test
    void everyoneAlwaysHasAmansiSupportAtTheTopEvenWithNothingElseGoingOn() throws Exception {
        for (var actor : new String[] {customer, vendor, rider}) {
            var first = conversations(actor).get(0);
            assertThat(first.get("kind").asText()).isEqualTo("SUPPORT");
            assertThat(first.get("counterpart").get("displayName").asText()).isEqualTo("Naddina Support");
            assertThat(first.get("canSend").asBoolean()).isTrue();
        }
        var newcomer = bearer(UUID.randomUUID(), com.amansi.identityinfrastructure.domain.ActorType.CUSTOMER);
        var list = objectMapper.readTree(mockMvc.perform(get("/api/v1/customer/chat/conversations").header("Authorization", newcomer))
            .andReturn().getResponse().getContentAsString());
        assertThat(list).hasSize(1);
        assertThat(list.get(0).get("kind").asText()).isEqualTo("SUPPORT");
    }

    @Test
    void theSupportConversationIsTheSameEveryTimeAndStaysAtTheTop() throws Exception {
        var first = supportConversationOf(customer);
        assignRider();
        send(customer, UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText()), "to the restaurant");

        assertThat(supportConversationOf(customer)).isEqualTo(first);
        assertThat(conversations(customer).get(0).get("kind").asText()).isEqualTo("SUPPORT");
    }

    @Test
    void aCustomerWritesToSupportAndStaffSeeTheThread() throws Exception {
        var support = supportConversationOf(customer);
        send(customer, support, "My payment was taken twice");
        var admin = reader();

        var threads = adminGet(admin, "/threads");

        assertThat(threads.get("total").asLong()).isEqualTo(1);
        var thread = threads.get("items").get(0);
        assertThat(thread.get("id").asText()).isEqualTo(support.toString());
        assertThat(thread.get("counterpart").get("role").asText()).isEqualTo("CUSTOMER");
        assertThat(thread.get("unreadCount").asLong()).isEqualTo(1);
        assertThat(thread.get("lastMessage").get("body").asText()).isEqualTo("My payment was taken twice");
        assertThat(adminGet(admin, "/unread-threads").get("unread").asLong()).isEqualTo(1);
        assertThat(adminGet(admin, "/threads/" + support + "/messages").get("items")).hasSize(1);
    }

    @Test
    void threadsWithoutAMessageAreNotListed() throws Exception {
        supportConversationOf(customer);

        assertThat(adminGet(reader(), "/threads").get("total").asLong()).isZero();
    }

    @Test
    void staffAnswerAsAmansiSupportAndThePersonSeesItAsUnread() throws Exception {
        var support = supportConversationOf(vendor);
        send(vendor, support, "How do I change my opening hours?");
        var admin = agent();

        var reply = objectMapper.readTree(mockMvc.perform(post("/api/v1/admin/chat/threads/" + support + "/messages")
                .header("Authorization", admin).contentType("application/json").content(text(UUID.randomUUID(), "Open Restaurant, then Opening hours.")))
            .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString());

        assertThat(reply.get("senderRole").asText()).isEqualTo("SUPPORT");
        assertThat(reply.get("mine").asBoolean()).isTrue();
        var seenByVendor = conversations(vendor).get(0);
        assertThat(seenByVendor.get("unreadCount").asLong()).isEqualTo(1);
        assertThat(seenByVendor.get("lastMessage").get("senderRole").asText()).isEqualTo("SUPPORT");
        var history = read(getAs(vendor, "/conversations/" + support + "/messages")).get("items");
        assertThat(history.get(1).get("mine").asBoolean()).isFalse();
        assertThat(history.get(1).get("body").asText()).isEqualTo("Open Restaurant, then Opening hours.");
    }

    @Test
    void readingAThreadClearsItFromTheUnreadInbox() throws Exception {
        var support = supportConversationOf(rider);
        send(rider, support, "I cannot go online");
        var admin = agent();

        mockMvc.perform(post("/api/v1/admin/chat/threads/" + support + "/read").header("Authorization", admin)
            .contentType("application/json").content("{\"upToSequence\":1}")).andExpect(status().isNoContent());

        assertThat(adminGet(admin, "/unread-threads").get("unread").asLong()).isZero();
        assertThat(adminGet(admin, "/threads?unreadOnly=true").get("total").asLong()).isZero();
        assertThat(adminGet(admin, "/threads").get("total").asLong()).isEqualTo(1);
    }

    @Test
    void theSupportMessageThatIsNotYetReadShowsInTheUnreadFilter() throws Exception {
        var first = supportConversationOf(customer);
        var second = supportConversationOf(vendor);
        send(customer, first, "one");
        send(vendor, second, "two");
        var admin = agent();
        mockMvc.perform(post("/api/v1/admin/chat/threads/" + first + "/read").header("Authorization", admin)
            .contentType("application/json").content("{\"upToSequence\":1}")).andExpect(status().isNoContent());

        var unread = adminGet(admin, "/threads?unreadOnly=true");

        assertThat(unread.get("total").asLong()).isEqualTo(1);
        assertThat(unread.get("items").get(0).get("id").asText()).isEqualTo(second.toString());
    }

    @Test
    void onlyStaffWithSupportPermissionsCanUseTheInbox() throws Exception {
        var support = supportConversationOf(customer);
        send(customer, support, "hello");
        var nobody = adminBearer(Set.of());

        mockMvc.perform(get("/api/v1/admin/chat/threads").header("Authorization", nobody)).andExpect(status().isForbidden());
        mockMvc.perform(get("/api/v1/admin/chat/threads/" + support + "/messages").header("Authorization", nobody)).andExpect(status().isForbidden());
        mockMvc.perform(post("/api/v1/admin/chat/ws-ticket").header("Authorization", nobody)).andExpect(status().isForbidden());
        mockMvc.perform(post("/api/v1/admin/chat/threads/" + support + "/messages").header("Authorization", reader())
            .contentType("application/json").content(text(UUID.randomUUID(), "I may only read"))).andExpect(status().isForbidden());
    }

    @Test
    void staffCannotOpenAnOrderConversationThroughTheInbox() throws Exception {
        var orderChat = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());

        mockMvc.perform(get("/api/v1/admin/chat/threads/" + orderChat).header("Authorization", agent())).andExpect(status().isNotFound());
        mockMvc.perform(get("/api/v1/admin/chat/threads/" + orderChat + "/messages").header("Authorization", agent())).andExpect(status().isNotFound());
    }

    @Test
    void whatStaffDoWithSupportConversationsIsAudited() throws Exception {
        var support = supportConversationOf(customer);
        send(customer, support, "Where is my refund?");
        var admin = agent();

        mockMvc.perform(get("/api/v1/admin/chat/threads/" + support).header("Authorization", admin)).andExpect(status().isOk());
        mockMvc.perform(post("/api/v1/admin/chat/threads/" + support + "/messages").header("Authorization", admin)
            .contentType("application/json").content(text(UUID.randomUUID(), "On its way"))).andExpect(status().isCreated());

        var actions = jdbc.queryForList(
            "select action from platformadmin.audit_log where resource_id = ? order by occurred_at", String.class, support.toString());
        assertThat(actions).containsExactly("SUPPORT_CHAT_VIEWED", "SUPPORT_CHAT_REPLIED");
    }

    @Test
    void staffCanSendPhotosToo() throws Exception {
        var support = supportConversationOf(customer);
        send(customer, support, "here is the problem");
        var admin = agent();

        var upload = objectMapper.readTree(mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                .multipart("/api/v1/admin/chat/threads/" + support + "/images")
                .file(new org.springframework.mock.web.MockMultipartFile("file", "p", "image/png",
                    new byte[] {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0}))
                .header("Authorization", admin))
            .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString());

        mockMvc.perform(post("/api/v1/admin/chat/threads/" + support + "/messages").header("Authorization", admin)
            .contentType("application/json").content("{\"clientMessageId\":\"%s\",\"kind\":\"IMAGE\",\"imageId\":\"%s\"}"
                .formatted(UUID.randomUUID(), upload.get("imageId").asText())))
            .andExpect(status().isCreated()).andExpect(jsonPath("$.kind").value("IMAGE"));
    }

    @Test
    void staffCanSendVoiceMessagesToo() throws Exception {
        var support = supportConversationOf(customer);
        send(customer, support, "here is the problem");
        var admin = agent();

        var upload = objectMapper.readTree(mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                .multipart("/api/v1/admin/chat/threads/" + support + "/voice-notes")
                .file(new org.springframework.mock.web.MockMultipartFile("file", "v", "audio/webm",
                    new byte[] {0x1A, 0x45, (byte) 0xDF, (byte) 0xA3, 0, 0, 0, 0}))
                .param("durationMs", "3000").header("Authorization", admin))
            .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString());

        mockMvc.perform(post("/api/v1/admin/chat/threads/" + support + "/messages").header("Authorization", admin)
            .contentType("application/json").content("{\"clientMessageId\":\"%s\",\"kind\":\"VOICE\",\"voiceId\":\"%s\"}"
                .formatted(UUID.randomUUID(), upload.get("voiceId").asText())))
            .andExpect(status().isCreated());
    }
}
