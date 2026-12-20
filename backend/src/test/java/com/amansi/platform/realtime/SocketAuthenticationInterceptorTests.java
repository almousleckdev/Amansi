package com.amansi.platform.realtime;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.messaging.MessageDeliveryException;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.MessageHeaderAccessor;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class SocketAuthenticationInterceptorTests {

    private static final String SOCKET = "socket-1";
    private static final String TRACKING = "tracking";
    private static final String CHAT = "chat";

    private final UUID account = UUID.randomUUID();
    private final UUID party = UUID.randomUUID();
    private final InMemorySocketTicketStore store = new InMemorySocketTicketStore();
    private final MutableSocketSessionVerifier sessions = new MutableSocketSessionVerifier();
    private final SocketRegistry registry = new SocketRegistry();
    private final SocketTicketService tickets = new SocketTicketService(store, sessions);

    @BeforeEach
    void openSession() {
        sessions.open(account, "session-1");
    }

    private SocketAuthenticationInterceptor interceptor(SocketDestinationAuthorizer... authorizers) {
        return new SocketAuthenticationInterceptor(tickets, registry, List.of(authorizers));
    }

    private SocketIdentity identity(String scope) {
        return new SocketIdentity(scope, "CUSTOMER", account, "CUSTOMER", party, "session-1");
    }

    @Test
    void aValidTicketAuthenticatesTheSocketAndIsSingleUse() {
        var ticket = tickets.issue(TRACKING, "CUSTOMER", account, "CUSTOMER", party).value();
        var interceptor = interceptor();

        var sent = interceptor.preSend(StompFrames.connect(SOCKET, ticket), null);

        var accessor = MessageHeaderAccessor.getAccessor(sent, StompHeaderAccessor.class);
        assertThat(accessor.getUser()).isInstanceOfSatisfying(SocketPrincipal.class,
            principal -> assertThat(principal.identity().scope()).isEqualTo(TRACKING));
        assertThat(registry.authenticatedSessions()).containsKey(SOCKET);
        assertThatThrownBy(() -> interceptor.preSend(StompFrames.connect("socket-2", ticket), null))
            .isInstanceOf(MessageDeliveryException.class);
    }

    @Test
    void connectingWithoutOrWithAnUnknownTicketIsRefused() {
        var interceptor = interceptor();

        assertThatThrownBy(() -> interceptor.preSend(StompFrames.connect(SOCKET, null), null))
            .isInstanceOf(MessageDeliveryException.class);
        assertThatThrownBy(() -> interceptor.preSend(StompFrames.connect(SOCKET, "forged"), null))
            .isInstanceOf(MessageDeliveryException.class);
        assertThat(registry.authenticatedSessions()).isEmpty();
    }

    @Test
    void aTicketForAReplacedSessionIsRefused() {
        var ticket = tickets.issue(TRACKING, "CUSTOMER", account, "CUSTOMER", party).value();
        sessions.open(account, "session-2");

        assertThatThrownBy(() -> interceptor().preSend(StompFrames.connect(SOCKET, ticket), null))
            .isInstanceOf(MessageDeliveryException.class);
    }

    @Test
    void aSubscriptionNobodyHandlesIsRefused() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));

        assertThatThrownBy(() -> interceptor.preSend(
            StompFrames.subscribe(SOCKET, identity(TRACKING), "sub-1", "/topic/unknown.1"), null))
            .isInstanceOf(MessageDeliveryException.class);
    }

    @Test
    void aSubscriptionHandledOnlyByAnotherScopeIsRefused() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(CHAT, true));

        assertThatThrownBy(() -> interceptor.preSend(
            StompFrames.subscribe(SOCKET, identity(TRACKING), "sub-1", StubSocketDestinationAuthorizer.TOPIC + "1"), null))
            .isInstanceOf(MessageDeliveryException.class);
    }

    @Test
    void theAuthorizerDecidesWhetherASubscriptionIsAllowed() {
        var allowed = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));
        var denied = interceptor(new StubSocketDestinationAuthorizer(TRACKING, false));
        var frame = StompFrames.subscribe(SOCKET, identity(TRACKING), "sub-1", StubSocketDestinationAuthorizer.TOPIC + "1");

        assertThatCode(() -> allowed.preSend(frame, null)).doesNotThrowAnyException();
        assertThatThrownBy(() -> denied.preSend(frame, null)).isInstanceOf(MessageDeliveryException.class);
    }

    @Test
    void aClientCannotSendToADestinationThatOnlyHandlesSubscriptions() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));

        assertThatThrownBy(() -> interceptor.preSend(
            StompFrames.send(SOCKET, identity(TRACKING), StubSocketDestinationAuthorizer.TOPIC + "1"), null))
            .isInstanceOf(MessageDeliveryException.class);
        assertThatCode(() -> interceptor.preSend(
            StompFrames.send(SOCKET, identity(TRACKING), StubSocketDestinationAuthorizer.APPLICATION + "ping"), null))
            .doesNotThrowAnyException();
    }

    @Test
    void aSendFromAnotherScopeIsRefused() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(CHAT, true));

        assertThatThrownBy(() -> interceptor.preSend(
            StompFrames.send(SOCKET, identity(TRACKING), StubSocketDestinationAuthorizer.APPLICATION + "ping"), null))
            .isInstanceOf(MessageDeliveryException.class);
    }

    @Test
    void aFrameFromAReplacedSessionEndsTheSocket() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));
        registry.authenticated(SOCKET, identity(TRACKING));
        sessions.open(account, "session-2");

        assertThatThrownBy(() -> interceptor.preSend(
            StompFrames.subscribe(SOCKET, identity(TRACKING), "sub-1", StubSocketDestinationAuthorizer.TOPIC + "1"), null))
            .isInstanceOf(MessageDeliveryException.class)
            .hasMessageContaining("session has ended");
        assertThat(registry.authenticatedSessions()).doesNotContainKey(SOCKET);
    }

    @Test
    void aFrameWithoutAnAuthenticatedIdentityIsRefused() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));
        var accessor = StompHeaderAccessor.create(org.springframework.messaging.simp.stomp.StompCommand.SUBSCRIBE);
        accessor.setSessionId(SOCKET);
        accessor.setDestination(StubSocketDestinationAuthorizer.TOPIC + "1");
        accessor.setSessionAttributes(new java.util.HashMap<>());
        var frame = org.springframework.messaging.support.MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertThatThrownBy(() -> interceptor.preSend(frame, null)).isInstanceOf(MessageDeliveryException.class);
    }

    @Test
    void aSocketCannotHoldMoreThanTheSubscriptionLimit() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));
        var identity = identity(TRACKING);
        for (var index = 0; index < SocketAuthenticationInterceptor.MAX_SUBSCRIPTIONS; index++) {
            var frame = StompFrames.subscribe(SOCKET, identity, "sub-" + index, StubSocketDestinationAuthorizer.TOPIC + index);
            interceptor.preSend(frame, null);
        }

        assertThatThrownBy(() -> interceptor.preSend(
            StompFrames.subscribe(SOCKET, identity, "sub-extra", StubSocketDestinationAuthorizer.TOPIC + "extra"), null))
            .isInstanceOf(MessageDeliveryException.class)
            .hasMessageContaining("too many");
    }

    @Test
    void unsubscribingFreesRoomForAnotherSubscription() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));
        var identity = identity(TRACKING);
        for (var index = 0; index < SocketAuthenticationInterceptor.MAX_SUBSCRIPTIONS; index++) {
            interceptor.preSend(StompFrames.subscribe(SOCKET, identity, "sub-" + index, StubSocketDestinationAuthorizer.TOPIC + index), null);
        }
        interceptor.preSend(StompFrames.unsubscribe(SOCKET, identity, "sub-0"), null);

        assertThatCode(() -> interceptor.preSend(
            StompFrames.subscribe(SOCKET, identity, "sub-extra", StubSocketDestinationAuthorizer.TOPIC + "extra"), null))
            .doesNotThrowAnyException();
    }

    @Test
    void aSubscriptionWithoutAnIdentifierIsRefusedCleanly() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));

        assertThatThrownBy(() -> interceptor.preSend(
            StompFrames.subscribeWithoutId(SOCKET, identity(TRACKING), StubSocketDestinationAuthorizer.TOPIC + "1"), null))
            .isInstanceOf(MessageDeliveryException.class)
            .hasMessageContaining("not yours");
    }

    @Test
    void unsubscribingWithoutAnIdentifierIsIgnored() {
        var interceptor = interceptor(new StubSocketDestinationAuthorizer(TRACKING, true));

        assertThatCode(() -> interceptor.preSend(StompFrames.unsubscribeWithoutId(SOCKET, identity(TRACKING)), null))
            .doesNotThrowAnyException();
    }

    @Test
    void ticketsLastThirtySeconds() {
        assertThat(SocketTicketService.LIFETIME).isEqualTo(Duration.ofSeconds(30));
        assertThat(tickets.issue(TRACKING, "CUSTOMER", account, "CUSTOMER", party).expiresInSeconds()).isEqualTo(30);
    }
}
