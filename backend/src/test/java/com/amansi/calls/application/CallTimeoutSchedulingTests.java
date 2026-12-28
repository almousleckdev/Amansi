package com.amansi.calls.application;

import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.VoiceRooms;
import com.amansi.calls.infrastructure.CallSchedulingConfiguration;
import com.amansi.platform.SchedulingConfig;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;

import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.Mockito.clearInvocations;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class CallTimeoutSchedulingTests {

    private final CallRepository calls = mock(CallRepository.class);

    @Test
    void aSlowJobElsewhereDoesNotDelayTheEndOfACall() {
        when(calls.dueIds(any(), anyInt())).thenReturn(List.of());
        new ApplicationContextRunner()
            .withPropertyValues("amansi.jobs.enabled=true", "amansi.calls.scan-interval=PT0.05S")
            .withUserConfiguration(SchedulingConfig.class, CallSchedulingConfiguration.class)
            .withBean("realtimeScheduler", ThreadPoolTaskScheduler.class)
            .withBean("messageBrokerTaskScheduler", ThreadPoolTaskScheduler.class)
            .withBean(CallRepository.class, () -> calls)
            .withBean(CallExpiryService.class, () -> mock(CallExpiryService.class))
            .withBean(Clock.class, Clock::systemUTC)
            .withBean(BlockingScheduledTask.class)
            .withBean(CallTimeoutJob.class)
            .run(context -> {
                var blocker = context.getBean(BlockingScheduledTask.class);
                try {
                    assertThat(blocker.started.await(5, TimeUnit.SECONDS)).isTrue();
                    clearInvocations(calls);
                    verify(calls, timeout(3000).atLeast(2)).dueIds(any(), anyInt());
                } finally {
                    blocker.release.countDown();
                }
            });
    }

    @Test
    void aSlowLiveKitDoesNotDelayTheThreeMinuteCut() {
        var asking = new CountDownLatch(1);
        var answer = new CountDownLatch(1);
        when(calls.dueIds(any(), anyInt())).thenReturn(List.of());
        when(calls.idsToCheck(any(), any(), anyInt())).thenAnswer(question -> {
            asking.countDown();
            answer.await(10, TimeUnit.SECONDS);
            return List.of();
        });
        new ApplicationContextRunner()
            .withPropertyValues("amansi.jobs.enabled=true", "amansi.calls.scan-interval=PT0.05S")
            .withUserConfiguration(SchedulingConfig.class, CallSchedulingConfiguration.class)
            .withBean(CallRepository.class, () -> calls)
            .withBean(CallExpiryService.class, () -> mock(CallExpiryService.class))
            .withBean(CallPresenceService.class, () -> mock(CallPresenceService.class))
            .withBean(VoiceRooms.class, () -> mock(VoiceRooms.class))
            .withBean(CallProperties.class, CallTimeoutSchedulingTests::properties)
            .withBean(Clock.class, Clock::systemUTC)
            .withBean(CallTimeoutJob.class)
            .withBean(CallRoomJob.class)
            .run(context -> {
                try {
                    assertThat(asking.await(5, TimeUnit.SECONDS)).isTrue();
                    clearInvocations(calls);
                    verify(calls, timeout(3000).atLeast(2)).dueIds(any(), anyInt());
                } finally {
                    answer.countDown();
                }
            });
    }

    private static CallProperties properties() {
        return new CallProperties(true, Duration.ofSeconds(45), Duration.ofSeconds(20), Duration.ofSeconds(180),
            Duration.ofSeconds(20), 5, Duration.ofMinutes(10), 10, Duration.ofMinutes(1));
    }
}
