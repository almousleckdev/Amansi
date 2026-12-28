package com.amansi.chat.interfaces;

import com.amansi.identityinfrastructure.domain.ActorType;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.ResultActions;

import java.util.Arrays;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatVoiceIntegrationTests extends ChatTestBase {

    private static final byte[] M4A = {0, 0, 0, 0x20, 'f', 't', 'y', 'p', 'M', '4', 'A', ' '};
    private static final byte[] WEBM = {0x1A, 0x45, (byte) 0xDF, (byte) 0xA3, 0, 0, 0, 0};
    private static final byte[] OGG = {'O', 'g', 'g', 'S', 0, 0, 0, 0};

    UUID withRestaurant;

    @BeforeEach
    void findTheChat() throws Exception {
        withRestaurant = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
        conversationWith(vendor, "CUSTOMER");
    }

    private ResultActions upload(String authorization, UUID conversation, String type, byte[] content, long durationMs)
            throws Exception {
        return mockMvc.perform(multipart(base(authorization) + "/conversations/" + conversation + "/voice-notes")
            .file(new MockMultipartFile("file", "voice", type, content)).param("durationMs", String.valueOf(durationMs))
            .header("Authorization", authorization));
    }

    private UUID uploaded(String authorization, UUID conversation) throws Exception {
        var response = read(upload(authorization, conversation, "audio/mp4", M4A, 4200).andExpect(status().isCreated()));
        return UUID.fromString(response.get("voiceId").asText());
    }

    private ResultActions send(String authorization, UUID conversation, UUID voiceId) throws Exception {
        return postAs(authorization, "/conversations/" + conversation + "/messages",
            "{\"clientMessageId\":\"%s\",\"kind\":\"VOICE\",\"voiceId\":\"%s\",\"body\":\"ignored\"}"
                .formatted(UUID.randomUUID(), voiceId));
    }

    @Test
    void aRecordingIsUploadedThenSentAndTheOtherSideCanPlayIt() throws Exception {
        send(customer, withRestaurant, uploaded(customer, withRestaurant)).andExpect(status().isCreated())
            .andExpect(jsonPath("$.kind").value("VOICE")).andExpect(jsonPath("$.body").doesNotExist());

        var seen = read(getAs(vendor, "/conversations/" + withRestaurant + "/messages")).get("items").get(0);
        assertThat(seen.get("voiceUrl").asText()).endsWith(".m4a");
        assertThat(seen.get("voiceDurationMs").asLong()).isEqualTo(4200);
    }

    @Test
    void theRestaurantAndTheRiderCanSendOneToo() throws Exception {
        send(vendor, withRestaurant, uploaded(vendor, withRestaurant)).andExpect(status().isCreated());
        assignRider();
        pickUp();
        var withRider = UUID.fromString(conversationWith(customer, "RIDER").get("id").asText());

        send(rider, withRider, uploaded(rider, withRider)).andExpect(status().isCreated());
    }

    @Test
    void phoneAndBrowserRecordingsAreAccepted() throws Exception {
        upload(customer, withRestaurant, "audio/x-m4a", M4A, 2000).andExpect(status().isCreated());
        upload(customer, withRestaurant, "audio/webm;codecs=opus", WEBM, 2000).andExpect(status().isCreated());
        upload(customer, withRestaurant, "audio/ogg", OGG, 2000).andExpect(status().isCreated());
    }

    @Test
    void anythingThatIsNotARealRecordingIsRefused() throws Exception {
        upload(customer, withRestaurant, "audio/mp4", "<script>alert(1)</script>".getBytes(), 2000).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "audio/webm", M4A, 2000).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "video/mp4", M4A, 2000).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "audio/mp4", new byte[0], 2000).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "audio/mp4", Arrays.copyOf(M4A, 5 * 1024 * 1024 + 1), 2000).andExpect(status().isBadRequest());
    }

    @Test
    void aRecordingMustLastBetweenOneSecondAndTwoMinutes() throws Exception {
        upload(customer, withRestaurant, "audio/mp4", M4A, 999).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "audio/mp4", M4A, 120_001).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "audio/mp4", M4A, 120_000).andExpect(status().isCreated());
    }

    @Test
    void aRecordingCanBeSentOnlyOnceAndOnlyByThePersonWhoMadeIt() throws Exception {
        var mine = uploaded(customer, withRestaurant);
        var theirs = uploaded(vendor, withRestaurant);

        send(customer, withRestaurant, theirs).andExpect(status().isBadRequest());
        send(customer, withRestaurant, mine).andExpect(status().isCreated());
        send(customer, withRestaurant, mine).andExpect(status().isBadRequest());
        send(customer, withRestaurant, UUID.randomUUID()).andExpect(status().isBadRequest());
    }

    @Test
    void aVoiceMessageCannotCarryAnAddressFromTheOutsideWorld() throws Exception {
        postAs(customer, "/conversations/" + withRestaurant + "/messages",
            "{\"clientMessageId\":\"%s\",\"kind\":\"VOICE\",\"voiceUrl\":\"https://evil.example/a.m4a\"}".formatted(UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }

    @Test
    void outsidersCannotUploadARecordingIntoAChat() throws Exception {
        mockMvc.perform(multipart("/api/v1/customer/chat/conversations/" + withRestaurant + "/voice-notes")
            .file(new MockMultipartFile("file", "voice", "audio/mp4", M4A)).param("durationMs", "2000")
            .header("Authorization", bearer(UUID.randomUUID(), ActorType.CUSTOMER)))
            .andExpect(status().isNotFound());
    }

    @Test
    void noRecordingCanBeSentOnceTheChatHasEnded() throws Exception {
        assignRider();
        var made = uploaded(customer, withRestaurant);
        deliverWithTheRightCode();

        upload(customer, withRestaurant, "audio/mp4", M4A, 2000).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
        send(customer, withRestaurant, made).andExpect(status().isConflict());
    }

    @Test
    void uploadingTooFastIsStopped() throws Exception {
        for (var number = 0; number < 10; number++) {
            uploaded(customer, withRestaurant);
        }

        upload(customer, withRestaurant, "audio/mp4", M4A, 2000).andExpect(status().isTooManyRequests());
    }
}
