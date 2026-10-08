package com.amansi.chat.infrastructure;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.listener.ChannelTopic;
import org.springframework.data.redis.listener.RedisMessageListenerContainer;

@Configuration
class ChatRelayConfiguration {

    @Bean
    RedisMessageListenerContainer chatEventListenerContainer(
            RedisConnectionFactory connectionFactory, RedisChatEventRelay relay) {
        var container = new RedisMessageListenerContainer();
        container.setConnectionFactory(connectionFactory);
        container.addMessageListener(relay, new ChannelTopic(RedisChatEventPublisher.CHANNEL));
        return container;
    }
}
