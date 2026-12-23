package com.amansi.platform.realtime;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.task.SyncTaskExecutor;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.listener.ChannelTopic;
import org.springframework.data.redis.listener.RedisMessageListenerContainer;

@Configuration
class RealtimeRelayConfiguration {

    @Bean
    RedisMessageListenerContainer realtimeEventListenerContainer(
            RedisConnectionFactory connectionFactory, RealtimeRelay relay) {
        var container = new RedisMessageListenerContainer();
        container.setConnectionFactory(connectionFactory);
        container.setTaskExecutor(new SyncTaskExecutor());
        container.addMessageListener(relay, new ChannelTopic(RedisRealtimeBroadcaster.CHANNEL));
        return container;
    }
}
