package com.amansi.platform.realtime;

import org.junit.jupiter.api.Test;
import org.springframework.boot.env.YamlPropertySourceLoader;
import org.springframework.core.io.ClassPathResource;

import static org.assertj.core.api.Assertions.assertThat;

class RedisTimeoutTests {

    @Test
    void aStalledRedisIsGivenUpQuickly() throws Exception {
        var settings = new YamlPropertySourceLoader().load("application", new ClassPathResource("application.yml")).get(0);

        assertThat(settings.getProperty("spring.data.redis.timeout")).hasToString("3s");
        assertThat(settings.getProperty("spring.data.redis.connect-timeout")).hasToString("3s");
    }
}
