package com.amansi.platform;

import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationContext;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.scheduling.annotation.ScheduledAnnotationBeanPostProcessor;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class TestConfigurationIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    ConfigurableEnvironment environment;

    @Autowired
    ApplicationContext context;

    @Test
    void scheduledJobsAreDisabledInTests() {
        assertThat(environment.getProperty("amansi.jobs.enabled")).isEqualTo("false");
        assertThat(context.getBeanNamesForType(ScheduledAnnotationBeanPostProcessor.class)).isEmpty();
    }

    @Test
    void theStripeSettingsAreTheTestPlaceholders() {
        assertThat(environment.getProperty("amansi.payments.stripe.secret-key"))
            .isEqualTo("sk_test_placeholder_not_a_real_key");
        assertThat(environment.getProperty("amansi.payments.stripe.webhook-secret"))
            .isEqualTo("whsec_test_placeholder_not_a_real_secret");
    }
}
