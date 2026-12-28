package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallRole;
import com.amansi.calls.domain.JoinKey;
import com.amansi.calls.domain.RoomPresence;
import com.amansi.calls.domain.VoiceRooms;
import com.amansi.platform.api.ProviderUnavailableException;
import org.jspecify.annotations.Nullable;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.net.http.HttpClient;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

class LiveKitVoiceRooms implements VoiceRooms {

    private static final String SERVICE = "/twirp/livekit.RoomService/";
    private static final String UNKNOWN_ROOM = "not_found";
    private static final int PEOPLE = 2;
    private static final long KEEP_EMPTY_SECONDS = 60;

    private final LiveKitTokens tokens;
    private final RestClient client;

    LiveKitVoiceRooms(LiveKitSettings settings, LiveKitTokens tokens, Duration timeout) {
        this.tokens = tokens;
        this.client = clientFor(settings.httpUrl(), timeout);
    }

    @Override
    public boolean isAvailable() {
        return true;
    }

    @Override
    public void open(UUID callId) {
        call("CreateRoom", tokens.manageRooms(),
            new LiveKitCreateRoomRequest(callId.toString(), PEOPLE, KEEP_EMPTY_SECONDS, KEEP_EMPTY_SECONDS), Void.class);
    }

    @Override
    public void close(UUID callId) {
        call("DeleteRoom", tokens.manageRooms(), new LiveKitRoomRequest(callId.toString()), Void.class);
    }

    @Override
    public RoomPresence presenceIn(UUID callId) {
        var room = callId.toString();
        var answer = call("ListParticipants", tokens.inspect(room), new LiveKitRoomRequest(room), LiveKitParticipants.class);
        if (answer == null || answer.participants() == null) {
            return RoomPresence.nobody();
        }
        return new RoomPresence(
            sinceOf(answer.participants(), CallRole.CUSTOMER), sinceOf(answer.participants(), CallRole.RIDER));
    }

    @Override
    public JoinKey joinKey(UUID callId, CallRole role) {
        return tokens.joinKey(callId, role);
    }

    private <T> @Nullable T call(String method, String token, Object request, Class<T> answer) {
        try {
            return client.post().uri(SERVICE + method)
                .contentType(MediaType.APPLICATION_JSON)
                .headers(headers -> headers.setBearerAuth(token))
                .body(request)
                .retrieve()
                .body(answer);
        } catch (HttpClientErrorException.NotFound missing) {
            if (missing.getResponseBodyAsString().contains(UNKNOWN_ROOM)) {
                return null;
            }
            throw unavailable(missing);
        } catch (RestClientException failure) {
            throw unavailable(failure);
        }
    }

    private static ProviderUnavailableException unavailable(RestClientException failure) {
        return new ProviderUnavailableException("the voice service did not answer", failure);
    }

    private static @Nullable Instant sinceOf(List<LiveKitParticipant> participants, CallRole role) {
        return participants.stream()
            .filter(participant -> LiveKitIdentity.of(role).equals(participant.identity()) && participant.hasSound())
            .map(LiveKitParticipant::since)
            .findFirst()
            .orElse(null);
    }

    private static RestClient clientFor(String baseUrl, Duration timeout) {
        var factory = new JdkClientHttpRequestFactory(
            HttpClient.newBuilder().version(HttpClient.Version.HTTP_1_1).connectTimeout(timeout).build());
        factory.setReadTimeout(timeout);
        return RestClient.builder().baseUrl(baseUrl).requestFactory(factory).build();
    }
}
