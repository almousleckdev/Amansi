package com.amansi.chat.interfaces;

import com.amansi.booking.domain.BookingContactReader;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.AccountInbox;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.JsonNode;

import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class ChatBookingIntegrationTests extends ChatTestBase {

    @Autowired AccountNotificationService notifications;
    @Autowired BookingContactReader contacts;

    private UUID guestId;
    private String guest;
    private Instant tomorrow;
    private UUID booking;

    @BeforeEach
    void aGuestWithoutAnyOrderAsksForATable() {
        guestId = UUID.randomUUID();
        guest = strangerCustomer(guestId);
        tomorrow = clock.instant().plus(Duration.ofDays(1)).truncatedTo(ChronoUnit.HOURS);
        booking = seed.booking(guestId, businessId, event.locationId(), tomorrow, 2, "PENDING");
    }

    private ResultActions openAs(String authorization) throws Exception {
        return postAs(authorization, "/conversations/bookings", "{\"bookingId\":\"%s\"}".formatted(booking));
    }

    private JsonNode opened(String authorization) throws Exception {
        return read(openAs(authorization).andExpect(status().isOk()));
    }

    private JsonNode messagesOf(String authorization, UUID thread) throws Exception {
        return read(getAs(authorization, "/conversations/" + thread + "/messages")).get("items");
    }

    @Test
    void theRestaurantAndTheGuestTalkAsSoonAsTheBookingIsSent() throws Exception {
        var forTheRestaurant = opened(vendor);
        var thread = UUID.fromString(forTheRestaurant.get("id").asText());

        assertThat(forTheRestaurant.get("canSend").asBoolean()).isTrue();
        assertThat(forTheRestaurant.get("booking").get("id").asText()).isEqualTo(booking.toString());
        assertThat(forTheRestaurant.get("booking").get("partySize").asInt()).isEqualTo(2);
        assertThat(forTheRestaurant.get("booking").get("accepted").asBoolean()).isFalse();
        send(vendor, thread, "Une place au calme ?");

        assertThat(opened(guest).get("id").asText()).isEqualTo(thread.toString());
        assertThat(messagesOf(guest, thread)).hasSize(1);
    }

    @Test
    void theGuestCanAlsoWriteFromTheRestaurantPage() throws Exception {
        postAs(guest, "/conversations/restaurants", "{\"businessId\":\"%s\"}".formatted(businessId))
            .andExpect(status().isOk()).andExpect(jsonPath("$.canSend").value(true));
    }

    @Test
    void nobodyElseOpensTheChatOfABooking() throws Exception {
        openAs(strangerCustomer()).andExpect(status().isNotFound());
        openAs(rider).andExpect(status().isNotFound());
        openAs(bearer(seed.staffAccount(seed.business("Chez Bakary", "ACTIVE")), ActorType.VENDOR_STAFF))
            .andExpect(status().isNotFound());
    }

    @Test
    void theChatIsReadOnlyOnceTheBookingIsOver() throws Exception {
        var thread = UUID.fromString(opened(guest).get("id").asText());
        seed.setBookingStatus(booking, "DECLINED");

        var closed = opened(guest);

        assertThat(closed.get("canSend").asBoolean()).isFalse();
        assertThat(closed.get("booking").isNull()).isTrue();
        postAs(vendor, "/conversations/" + thread + "/messages", text(UUID.randomUUID(), "Trop tard"))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
    }

    @Test
    void aBookingThatEndedWithoutAnyChatOpensNone() throws Exception {
        seed.setBookingStatus(booking, "CANCELLED");

        openAs(vendor).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CHAT_ENDED"));
    }

    @Test
    void anAcceptedBookingStaysOpenUntilTheVisitEnds() {
        seed.setBookingStatus(booking, "ACCEPTED");

        assertThat(contacts.find(booking, tomorrow.plus(Duration.ofMinutes(119))).orElseThrow().open()).isTrue();
        assertThat(contacts.find(booking, tomorrow.plus(Duration.ofMinutes(121))).orElseThrow().open()).isFalse();
    }

    @Test
    void aRequestNobodyAnsweredClosesAtItsHour() {
        assertThat(contacts.find(booking, tomorrow.minusSeconds(60)).orElseThrow().open()).isTrue();
        assertThat(contacts.find(booking, tomorrow.plusSeconds(60)).orElseThrow().open()).isFalse();
    }

    @Test
    void aTableChangeIsToldOnceWithTheWordOfTheRestaurant() throws Exception {
        seed.hoursEveryDay(event.locationId(), businessId, "00:00", "23:59");
        var first = seed.diningTable(businessId, event.locationId(), 6, true);
        var second = seed.diningTable(businessId, event.locationId(), 8, true);
        seed.setBookingStatus(booking, "ACCEPTED");
        seed.holdTable(booking, businessId, first, tomorrow.toString(), tomorrow.plus(Duration.ofHours(2)).toString());

        moveTo(second, "Plus au calme").andExpect(status().isOk());
        moveTo(second, "Encore").andExpect(status().isOk());

        var inbox = new AccountInbox(notifications, guestId);
        assertThat(inbox.whenAtLeast(1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.BOOKING_TABLE_CHANGED);
            assertThat(notification.params()).containsEntry("tables", "8").containsEntry("bookingId", booking.toString());
        });
        assertThat(opened(guest).get("booking").get("tables").get(0).asInt()).isEqualTo(8);
        assertThat(opened(vendor).get("booking").get("tables").get(0).asInt()).isEqualTo(8);
        var thread = UUID.fromString(opened(guest).get("id").asText());
        awaitMessages(thread, 2);
        var messages = messagesOf(guest, thread);
        assertThat(messages).hasSize(2);
        assertThat(messages.get(0).get("kind").asText()).isEqualTo("TABLE_CHANGED");
        assertThat(messages.get(0).get("body").asText()).isEqualTo("8");
        assertThat(messages.get(1).get("body").asText()).isEqualTo("Plus au calme");
    }

    @Test
    void nobodyWritesATableChangeByHand() throws Exception {
        var thread = opened(guest).get("id").asText();

        postAs(guest, "/conversations/" + thread + "/messages",
            "{\"clientMessageId\":\"%s\",\"kind\":\"TABLE_CHANGED\",\"body\":\"1\"}".formatted(UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }

    private ResultActions moveTo(UUID table, String word) throws Exception {
        return mockMvc.perform(put("/api/v1/vendor/bookings/" + booking + "/tables").header("Authorization", vendor)
            .contentType("application/json")
            .content("{\"tableIds\":[\"%s\"],\"message\":\"%s\"}".formatted(table, word)));
    }

    private void awaitMessages(UUID thread, int count) {
        await(() -> {
            try {
                return messagesOf(guest, thread).size() >= count;
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        });
    }
}
