package com.amansi.platform.realtime;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.messaging.simp.config.ChannelRegistration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;
import org.springframework.web.socket.config.annotation.EnableWebSocketMessageBroker;
import org.springframework.web.socket.config.annotation.StompEndpointRegistry;
import org.springframework.web.socket.config.annotation.WebSocketMessageBrokerConfigurer;
import org.springframework.web.socket.config.annotation.WebSocketTransportRegistration;

@Configuration
@EnableWebSocketMessageBroker
class WebSocketConfiguration implements WebSocketMessageBrokerConfigurer {

    static final String ALLOWED_ORIGINS =
        "${amansi.realtime.allowed-origin-patterns:${amansi.chat.allowed-origin-patterns:http://localhost:*,http://127.0.0.1:*}}";

    private static final long[] HEARTBEAT_MILLIS = {10_000, 10_000};
    private static final int MESSAGE_SIZE_LIMIT = 16 * 1024;

    private final SocketAuthenticationInterceptor authentication;
    private final SocketRegistry registry;
    private final String[] allowedOrigins;

    WebSocketConfiguration(
            SocketAuthenticationInterceptor authentication, SocketRegistry registry,
            @Value(ALLOWED_ORIGINS) String[] allowedOrigins) {
        this.authentication = authentication;
        this.registry = registry;
        this.allowedOrigins = allowedOrigins;
    }

    @Bean
    ThreadPoolTaskScheduler realtimeScheduler() {
        var scheduler = new ThreadPoolTaskScheduler();
        scheduler.setPoolSize(2);
        scheduler.setThreadNamePrefix("realtime-heartbeat-");
        return scheduler;
    }

    @Override
    public void registerStompEndpoints(StompEndpointRegistry endpoints) {
        endpoints.addEndpoint(RealtimeEndpoint.PATH).setAllowedOriginPatterns(allowedOrigins);
    }

    @Override
    public void configureMessageBroker(MessageBrokerRegistry broker) {
        broker.enableSimpleBroker("/topic").setHeartbeatValue(HEARTBEAT_MILLIS).setTaskScheduler(realtimeScheduler());
        broker.setApplicationDestinationPrefixes("/app");
        broker.setPreservePublishOrder(true);
    }

    @Override
    public void configureClientInboundChannel(ChannelRegistration channel) {
        channel.interceptors(authentication);
    }

    @Override
    public void configureWebSocketTransport(WebSocketTransportRegistration transport) {
        transport.setMessageSizeLimit(MESSAGE_SIZE_LIMIT);
        transport.addDecoratorFactory(delegate -> new SocketHandlerDecorator(delegate, registry));
    }
}
