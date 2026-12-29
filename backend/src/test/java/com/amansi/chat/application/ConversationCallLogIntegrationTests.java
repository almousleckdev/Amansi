package com.amansi.chat.application;

import com.amansi.chat.domain.CallNote;
import com.amansi.chat.domain.CallOutcome;
import com.amansi.chat.domain.ConversationKind;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.MessageKind;
import com.amansi.chat.domain.MessageRepository;
import com.amansi.chat.domain.ParticipantStateRepository;
import com.amansi.chat.domain.Party;
import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.testsupport.DeliveryWorldTestBase;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

class ConversationCallLogIntegrationTests extends DeliveryWorldTestBase {

    @Autowired ConversationCallLog log;
    @Autowired DeviceTokenRepository devices;
    @Autowired ConversationRepository conversations;
    @Autowired MessageRepository messages;
    @Autowired ParticipantStateRepository states;

    UUID withRider;

    @BeforeEach
    void openTheChats() throws Exception {
        assignRider();
        pickUp();
        mockMvc.perform(get("/api/v1/customer/chat/conversations").header("Authorization", customer));
        withRider = conversations.findOfOrder(
            orderId, ConversationKind.CUSTOMER_RIDER, Party.customer(customerId), Party.rider(riderId)).orElseThrow().id();
    }

    @Test
    void aFinishedCallAppearsInTheHistoryAsWrittenByTheCaller() {
        log.append(answered());

        assertThat(history()).singleElement().satisfies(message -> {
            assertThat(message.kind()).isEqualTo(MessageKind.CALL);
            assertThat(message.body()).isEqualTo("Appel vocal");
            assertThat(message.sender()).isEqualTo(Party.customer(customerId));
            assertThat(message.call()).isEqualTo(new CallNote(CallOutcome.ANSWERED, Duration.ofSeconds(92)));
        });
    }

    @Test
    void bothAppsReceiveTheOutcomeAndTheDuration() throws Exception {
        log.append(answered());

        for (var side : List.of("customer", "driver")) {
            var item = read(mockMvc.perform(get("/api/v1/" + side + "/chat/conversations/" + withRider + "/messages")
                .header("Authorization", side.equals("customer") ? customer : rider))).get("items").get(0);
            assertThat(item.get("kind").asText()).isEqualTo("CALL");
            assertThat(item.get("callOutcome").asText()).isEqualTo("ANSWERED");
            assertThat(item.get("callDurationMs").asLong()).isEqualTo(92_000);
        }
    }

    @Test
    void onlyAMissedCallIsUnread() {
        log.append(answered());
        log.append(new CallLogEntry(
            withRider, ConversationSide.CUSTOMER, customerId, CallOutcome.REJECTED, null));
        assertThat(states.totalUnread(Party.rider(riderId))).isZero();

        log.append(missed());

        assertThat(states.totalUnread(Party.rider(riderId))).isEqualTo(1);
        assertThat(states.totalUnread(Party.customer(customerId))).isZero();
    }

    @Test
    void aMissedCallTellsAPersonWhoIsNotInTheApp() {
        devices.replace(new DeviceToken(riderId, null, "rider-phone", PushPlatform.ANDROID, "en", Instant.now()));
        pushes.reset();

        log.append(answered());
        assertThat(pushes.sent()).isEmpty();
        log.append(missed());

        assertThat(pushes.sent()).singleElement().satisfies(sent -> {
            assertThat(sent.token()).isEqualTo("rider-phone");
            assertThat(sent.message().data()).containsEntry("type", "MISSED_CALL")
                .containsEntry("conversationId", withRider.toString());
        });
    }

    @Test
    void aCallEndedByTheDeliveryIsStillRecorded() {
        deliverWithTheRightCode();
        await(() -> !conversations.findById(withRider).orElseThrow().isActive());

        log.append(answered());

        assertThat(history()).hasSize(1);
    }

    @Test
    void aDeletedConversationIsIgnored() {
        var orphan = new CallLogEntry(
            UUID.randomUUID(), ConversationSide.CUSTOMER, customerId, CallOutcome.MISSED, null);

        assertThatCode(() -> log.append(orphan)).doesNotThrowAnyException();

        assertThat(history()).isEmpty();
    }

    private CallLogEntry answered() {
        return new CallLogEntry(
            withRider, ConversationSide.CUSTOMER, customerId, CallOutcome.ANSWERED, Duration.ofSeconds(92));
    }

    private CallLogEntry missed() {
        return new CallLogEntry(withRider, ConversationSide.CUSTOMER, customerId, CallOutcome.MISSED, null);
    }

    private List<Message> history() {
        return messages.after(withRider, 0, 10);
    }
}
