package com.amansi.calls.infrastructure;

import com.amansi.platform.api.ProviderUnavailableException;
import com.github.tomakehurst.wiremock.WireMockServer;
import com.github.tomakehurst.wiremock.http.Fault;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static com.github.tomakehurst.wiremock.client.WireMock.aResponse;
import static com.github.tomakehurst.wiremock.client.WireMock.equalToJson;
import static com.github.tomakehurst.wiremock.client.WireMock.matching;
import static com.github.tomakehurst.wiremock.client.WireMock.okJson;
import static com.github.tomakehurst.wiremock.client.WireMock.post;
import static com.github.tomakehurst.wiremock.client.WireMock.postRequestedFor;
import static com.github.tomakehurst.wiremock.client.WireMock.urlEqualTo;
import static com.github.tomakehurst.wiremock.core.WireMockConfiguration.options;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class LiveKitVoiceRoomsTests {

    private static final String CREATE = "/twirp/livekit.RoomService/CreateRoom";
    private static final String DELETE = "/twirp/livekit.RoomService/DeleteRoom";
    private static final String LIST = "/twirp/livekit.RoomService/ListParticipants";
    private static final String NOT_FOUND = "{\"code\":\"not_found\",\"msg\":\"requested room does not exist\"}";

    private final WireMockServer liveKit = new WireMockServer(options().dynamicPort());
    private final UUID callId = UUID.randomUUID();
    private LiveKitVoiceRooms rooms;

    @BeforeEach
    void start() {
        liveKit.start();
        rooms = roomsWaitingAtMost(Duration.ofSeconds(10));
    }

    private LiveKitVoiceRooms roomsWaitingAtMost(Duration timeout) {
        var settings = LiveKitSettings.of(
            "ws://localhost:" + liveKit.port(), "APItest", "a-test-secret-that-is-long-enough-to-sign").orElseThrow();
        return new LiveKitVoiceRooms(settings, new LiveKitTokens(settings, Clock.systemUTC()), timeout);
    }

    @AfterEach
    void stop() {
        liveKit.stop();
    }

    @Test
    void aRoomIsCreatedForTwoPeople() {
        liveKit.stubFor(post(CREATE).willReturn(okJson("{\"sid\":\"RM_1\",\"name\":\"x\"}")));

        rooms.open(callId);

        liveKit.verify(postRequestedFor(urlEqualTo(CREATE)).withHeader("Authorization", matching("Bearer .+"))
            .withRequestBody(equalToJson("""
                {"name":"%s","max_participants":2,"empty_timeout":60,"departure_timeout":60}
                """.formatted(callId))));
    }

    @Test
    void aRoomIsClosedAndClosingAnUnknownRoomIsFine() {
        liveKit.stubFor(post(DELETE).willReturn(okJson("{}")));
        rooms.close(callId);
        liveKit.verify(postRequestedFor(urlEqualTo(DELETE))
            .withRequestBody(equalToJson("{\"room\":\"%s\"}".formatted(callId))));

        liveKit.stubFor(post(DELETE).willReturn(aResponse().withStatus(404).withBody(NOT_FOUND)));
        assertThatCode(() -> rooms.close(callId)).doesNotThrowAnyException();
    }

    @Test
    void onlyPeopleWithSoundCount() {
        liveKit.stubFor(post(LIST).willReturn(okJson("""
            {"participants":[
                {"identity":"customer","state":"ACTIVE","joined_at":"1798459200","joined_at_ms":"1798459200500"},
                {"identity":"rider","state":"JOINED","joined_at_ms":"1798459201000"},
                {"identity":"somebody","state":"ACTIVE","joined_at_ms":"1798459202000"}]}
            """)));

        var presence = rooms.presenceIn(callId);

        assertThat(presence.customerSince()).isEqualTo(Instant.ofEpochMilli(1798459200500L));
        assertThat(presence.riderSince()).isNull();
        assertThat(presence.both()).isFalse();
        assertThat(presence.bothSince()).isEmpty();
    }

    @Test
    void bothArePresentFromTheMomentTheSecondOneJoined() {
        liveKit.stubFor(post(LIST).willReturn(okJson("""
            {"participants":[
                {"identity":"customer","state":"ACTIVE","joinedAtMs":"1798459200500"},
                {"identity":"rider","state":"ACTIVE","joined_at":"1798459203"}]}
            """)));

        assertThat(rooms.presenceIn(callId).bothSince()).contains(Instant.ofEpochSecond(1798459203L));
    }

    @Test
    void anUnknownOrEmptyRoomHasNobody() {
        liveKit.stubFor(post(LIST).willReturn(aResponse().withStatus(404).withBody(NOT_FOUND)));
        assertThat(rooms.presenceIn(callId).both()).isFalse();

        liveKit.stubFor(post(LIST).willReturn(okJson("{}")));
        assertThat(rooms.presenceIn(callId).customerSince()).isNull();
    }

    @Test
    void aSlowOrBrokenLiveKitIsUnavailable() {
        liveKit.stubFor(post(CREATE).willReturn(aResponse().withStatus(500)));
        liveKit.stubFor(post(DELETE).willReturn(aResponse().withFixedDelay(2000)));
        liveKit.stubFor(post(LIST).willReturn(aResponse().withFault(Fault.CONNECTION_RESET_BY_PEER)));

        assertThatThrownBy(() -> rooms.open(callId)).isInstanceOf(ProviderUnavailableException.class);
        assertThatThrownBy(() -> roomsWaitingAtMost(Duration.ofMillis(300)).close(callId))
            .isInstanceOf(ProviderUnavailableException.class);
        assertThatThrownBy(() -> rooms.presenceIn(callId)).isInstanceOf(ProviderUnavailableException.class);
    }

    @Test
    void refusedCredentialsAreNotMistakenForAClosedRoom() {
        liveKit.stubFor(post(DELETE).willReturn(aResponse().withStatus(401)));

        assertThatThrownBy(() -> rooms.close(callId)).isInstanceOf(ProviderUnavailableException.class);
    }
}
