package com.amansi.chat.interfaces;

import com.amansi.identityinfrastructure.domain.ActorType;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.JsonNode;

import java.util.Arrays;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatImagesIntegrationTests extends ChatTestBase {

    private static final byte[] PNG = {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0};
    private static final byte[] JPEG = {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0, 0, 0, 0, 0, 0, 0, 0, 0};
    private static final byte[] WEBP = {0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 'W', 'E', 'B', 'P'};

    UUID withRestaurant;

    @BeforeEach
    void findTheChat() throws Exception {
        withRestaurant = UUID.fromString(conversationWith(customer, "VENDOR").get("id").asText());
        conversationWith(vendor, "CUSTOMER");
    }

    private ResultActions upload(String authorization, UUID conversation, String type, byte[] content) throws Exception {
        return mockMvc.perform(multipart(base(authorization) + "/conversations/" + conversation + "/images")
            .file(new MockMultipartFile("file", "photo", type, content)).header("Authorization", authorization));
    }

    private String imageMessage(UUID imageId, String caption) {
        return "{\"clientMessageId\":\"%s\",\"kind\":\"IMAGE\",\"imageId\":\"%s\"%s}".formatted(
            UUID.randomUUID(), imageId, caption == null ? "" : ",\"body\":\"" + caption + "\"");
    }

    private JsonNode uploaded(String authorization, UUID conversation, String type, byte[] content) throws Exception {
        return read(upload(authorization, conversation, type, content).andExpect(status().isCreated()));
    }

    @Test
    void aPhotoIsUploadedThenSentAndTheOtherSideSeesIt() throws Exception {
        var image = uploaded(customer, withRestaurant, "image/png", PNG);

        var sent = read(postAs(customer, "/conversations/" + withRestaurant + "/messages", imageMessage(UUID.fromString(image.get("imageId").asText()), "my receipt"))
            .andExpect(status().isCreated()));

        assertThat(sent.get("kind").asText()).isEqualTo("IMAGE");
        assertThat(sent.get("imageUrl").asText()).isEqualTo(image.get("url").asText());
        assertThat(sent.get("body").asText()).isEqualTo("my receipt");
        var seen = read(getAs(vendor, "/conversations/" + withRestaurant + "/messages")).get("items").get(0);
        assertThat(seen.get("kind").asText()).isEqualTo("IMAGE");
        assertThat(seen.get("imageUrl").asText()).isEqualTo(image.get("url").asText());
    }

    @Test
    void aPhotoNeedsNoCaption() throws Exception {
        var image = uploaded(vendor, withRestaurant, "image/jpeg", JPEG);

        postAs(vendor, "/conversations/" + withRestaurant + "/messages", imageMessage(UUID.fromString(image.get("imageId").asText()), null))
            .andExpect(status().isCreated()).andExpect(jsonPath("$.body").doesNotExist());
    }

    @Test
    void jpegPngAndWebpAreAccepted() throws Exception {
        uploaded(customer, withRestaurant, "image/jpeg", JPEG);
        uploaded(customer, withRestaurant, "image/png", PNG);
        uploaded(customer, withRestaurant, "image/webp", WEBP);
    }

    @Test
    void otherFilesAreRefused() throws Exception {
        upload(customer, withRestaurant, "image/gif", PNG).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "application/pdf", "%PDF-1.4".getBytes()).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "text/html", "<html></html>".getBytes()).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "image/svg+xml", "<svg></svg>".getBytes()).andExpect(status().isBadRequest());
    }

    @Test
    void aFileThatPretendsToBeAnImageIsRefused() throws Exception {
        upload(customer, withRestaurant, "image/png", "<script>alert(1)</script>".getBytes()).andExpect(status().isBadRequest());
        upload(customer, withRestaurant, "image/jpeg", PNG).andExpect(status().isBadRequest());
    }

    @Test
    void emptyAndOversizedImagesAreRefused() throws Exception {
        upload(customer, withRestaurant, "image/png", new byte[0]).andExpect(status().isBadRequest());
        var tooBig = Arrays.copyOf(PNG, 5 * 1024 * 1024 + 1);
        upload(customer, withRestaurant, "image/png", tooBig).andExpect(status().isBadRequest());
        var justRight = Arrays.copyOf(PNG, 5 * 1024 * 1024);
        upload(customer, withRestaurant, "image/png", justRight).andExpect(status().isCreated());
    }

    @Test
    void anImageMessageCannotCarryAnAddressFromTheOutsideWorld() throws Exception {
        var body = "{\"clientMessageId\":\"%s\",\"kind\":\"IMAGE\",\"imageUrl\":\"https://evil.example/pixel.png\"}".formatted(UUID.randomUUID());

        postAs(customer, "/conversations/" + withRestaurant + "/messages", body).andExpect(status().isBadRequest());
        postAs(customer, "/conversations/" + withRestaurant + "/messages",
            "{\"clientMessageId\":\"%s\",\"kind\":\"IMAGE\"}".formatted(UUID.randomUUID())).andExpect(status().isBadRequest());
        assertThat(read(getAs(customer, "/conversations/" + withRestaurant + "/messages")).get("items")).isEmpty();
    }

    @Test
    void anImageCanBeSentOnlyOnce() throws Exception {
        var imageId = UUID.fromString(uploaded(customer, withRestaurant, "image/png", PNG).get("imageId").asText());

        postAs(customer, "/conversations/" + withRestaurant + "/messages", imageMessage(imageId, null)).andExpect(status().isCreated());
        postAs(customer, "/conversations/" + withRestaurant + "/messages", imageMessage(imageId, null)).andExpect(status().isBadRequest());
    }

    @Test
    void anUnknownImageIsRefused() throws Exception {
        postAs(customer, "/conversations/" + withRestaurant + "/messages", imageMessage(UUID.randomUUID(), null))
            .andExpect(status().isBadRequest());
    }

    @Test
    void anImageUploadedByTheOtherSideCannotBeSentAsYourOwn() throws Exception {
        var restaurantsImage = UUID.fromString(uploaded(vendor, withRestaurant, "image/png", PNG).get("imageId").asText());

        postAs(customer, "/conversations/" + withRestaurant + "/messages", imageMessage(restaurantsImage, null))
            .andExpect(status().isBadRequest());
    }

    @Test
    void anImageUploadedInAnotherChatCannotBeReused() throws Exception {
        assignRider();
        pickUp();
        var otherChat = UUID.fromString(conversationWith(customer, "RIDER").get("id").asText());
        var imageId = UUID.fromString(uploaded(customer, otherChat, "image/png", PNG).get("imageId").asText());

        postAs(customer, "/conversations/" + withRestaurant + "/messages", imageMessage(imageId, null)).andExpect(status().isBadRequest());
        postAs(customer, "/conversations/" + otherChat + "/messages", imageMessage(imageId, null)).andExpect(status().isCreated());
    }

    @Test
    void outsidersCannotUploadIntoAChat() throws Exception {
        var stranger = bearer(UUID.randomUUID(), ActorType.CUSTOMER);

        mockMvc.perform(multipart("/api/v1/customer/chat/conversations/" + withRestaurant + "/images")
            .file(new MockMultipartFile("file", "photo", "image/png", PNG)).header("Authorization", stranger))
            .andExpect(status().isNotFound());
    }

    @Test
    void noImagesCanBeUploadedOnceTheChatHasEnded() throws Exception {
        assignRider();
        deliverWithTheRightCode();

        upload(customer, withRestaurant, "image/png", PNG).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
    }

    @Test
    void anImageTakenBeforeTheEndCannotBeSentAfterIt() throws Exception {
        assignRider();
        var imageId = UUID.fromString(uploaded(customer, withRestaurant, "image/png", PNG).get("imageId").asText());
        deliverWithTheRightCode();

        postAs(customer, "/conversations/" + withRestaurant + "/messages", imageMessage(imageId, null))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
    }

    @Test
    void uploadingTooFastIsStopped() throws Exception {
        for (var number = 0; number < 10; number++) {
            upload(customer, withRestaurant, "image/png", PNG).andExpect(status().isCreated());
        }

        upload(customer, withRestaurant, "image/png", PNG).andExpect(status().isTooManyRequests());
    }
}
