package com.amansi.notifications.interfaces;

import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingEmailSender;
import com.amansi.testsupport.RecordingEmailSenderConfiguration;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(RecordingEmailSenderConfiguration.class)
class ContactMessageControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String PATH = "/api/v1/public/contact-messages";

    @Autowired MockMvc mockMvc;
    @Autowired RecordingEmailSender emails;

    private String body(String email, String message) {
        return """
            {"senderName":"Awa Traoré","senderEmail":"%s","senderPhone":"+22370000000","subject":"Restaurant","body":"%s"}
            """.formatted(email, message);
    }

    private String freshEmail() {
        return "visitor-" + UUID.randomUUID() + "@example.com";
    }

    @Test
    void aVisitorWithoutAnAccountCanSendAMessageAndTheTeamReceivesIt() throws Exception {
        var email = freshEmail();

        mockMvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON).content(body(email, "Bonjour")))
            .andExpect(status().isAccepted());

        assertThat(emails.sent()).anySatisfy(sent -> {
            assertThat(sent.replyTo()).isEqualTo(email);
            assertThat(sent.textBody()).contains("Bonjour");
        });
    }

    @Test
    void anInvalidEmailAddressIsRefused() throws Exception {
        mockMvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON).content(body("not-an-email", "Bonjour")))
            .andExpect(status().isBadRequest());
    }

    @Test
    void anEmptyMessageIsRefused() throws Exception {
        mockMvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON).content(body(freshEmail(), " ")))
            .andExpect(status().isBadRequest());
    }

    @Test
    void aMessageOverFourThousandCharactersIsRefused() throws Exception {
        mockMvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON).content(body(freshEmail(), "a".repeat(4001))))
            .andExpect(status().isBadRequest());
    }

    @Test
    void theFourthMessageFromTheSameAddressInAnHourIsRefused() throws Exception {
        var email = freshEmail();
        for (int i = 0; i < 3; i++) {
            mockMvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON).content(body(email, "Bonjour")))
                .andExpect(status().isAccepted());
        }

        mockMvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON).content(body(email, "Bonjour")))
            .andExpect(status().isTooManyRequests())
            .andExpect(jsonPath("$.code").value("RATE_LIMITED"));
    }
}
