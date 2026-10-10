package com.amansi.platform;

import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationContext;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;
import org.springframework.test.context.ActiveProfiles;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class ApplicationTaskExecutorIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired ApplicationContext context;

    @Test
    void asynchronousListenersKeepTheApplicationPoolEvenThoughWebSocketsAddTheirOwnExecutors() {
        var executor = context.getBean("taskExecutor");

        assertThat(executor).isInstanceOf(ThreadPoolTaskExecutor.class);
        assertThat(context.getBean("applicationTaskExecutor")).isSameAs(executor);
        assertThat(((ThreadPoolTaskExecutor) executor).getCorePoolSize()).isPositive();
    }
}
