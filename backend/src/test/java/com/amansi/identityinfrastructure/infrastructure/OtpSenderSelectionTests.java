package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.domain.OtpSender;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;

import java.time.Clock;

import static org.assertj.core.api.Assertions.assertThat;

class OtpSenderSelectionTests {

    private final ApplicationContextRunner runner = new ApplicationContextRunner()
        .withBean(Clock.class, Clock::systemUTC)
        .withUserConfiguration(OrangeSmsConfiguration.class, SmsProviderGuard.class, LoggingOtpSender.class);

    private static final String[] COMPLETE_ORANGE = {
        "amansi.sms.provider=orange",
        "amansi.sms.orange.authorization-header=Basic abc",
        "amansi.sms.orange.token-url=https://api.orange.com/oauth/v3/token",
        "amansi.sms.orange.sms-url=https://api.orange.com/smsmessaging/v1/outbound/{sender}/requests",
        "amansi.sms.orange.sender-number=tel:+22370000000",
        "amansi.sms.orange.sender-name=Naddina"
    };

    @Test
    void usesTheLoggingSenderWhenNoProviderIsConfigured() {
        runner.run(context -> {
            assertThat(context).hasSingleBean(OtpSender.class);
            assertThat(context.getBean(OtpSender.class)).isInstanceOf(LoggingOtpSender.class);
        });
    }

    @Test
    void usesTheLoggingSenderWhenTheProviderIsLog() {
        runner.withPropertyValues("amansi.sms.provider=log").run(context ->
            assertThat(context.getBean(OtpSender.class)).isInstanceOf(LoggingOtpSender.class));
    }

    @Test
    void usesOnlyTheOrangeSenderWhenTheProviderIsOrange() {
        runner.withPropertyValues(COMPLETE_ORANGE).run(context -> {
            assertThat(context).hasSingleBean(OtpSender.class);
            assertThat(context.getBean(OtpSender.class)).isInstanceOf(OrangeOtpSender.class);
        });
    }

    @Test
    void refusesToStartWhenOrangeIsSelectedWithoutConfiguration() {
        runner.withPropertyValues("amansi.sms.provider=orange").run(context ->
            assertThat(context).hasFailed());
    }

    @Test
    void refusesToStartWhenTheOrangeConfigurationIsIncomplete() {
        runner.withPropertyValues(COMPLETE_ORANGE)
            .withPropertyValues("amansi.sms.orange.authorization-header=")
            .run(context -> assertThat(context).hasFailed());
    }

    @Test
    void refusesToStartForAnUnknownProvider() {
        runner.withPropertyValues("amansi.sms.provider=carrier-pigeon").run(context ->
            assertThat(context).hasFailed());
    }
}
