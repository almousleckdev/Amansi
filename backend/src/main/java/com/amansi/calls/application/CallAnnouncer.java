package com.amansi.calls.application;

import com.amansi.calls.domain.CallEndReason;
import com.amansi.calls.domain.CallEventPublisher;
import com.amansi.calls.domain.CallRepository;
import com.amansi.calls.domain.CallRinger;
import com.amansi.calls.domain.CallStatus;
import com.amansi.calls.domain.VoiceCall;
import com.amansi.platform.transaction.AfterCommit;
import jakarta.annotation.PreDestroy;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.TimeUnit;

@Component
class CallAnnouncer {

    private static final Logger log = LoggerFactory.getLogger(CallAnnouncer.class);
    private static final Duration PATIENCE_WHEN_STOPPING = Duration.ofSeconds(5);

    private final CallRepository calls;
    private final CallRinger ringer;
    private final CallEventPublisher publisher;
    private final AfterCommit afterCommit;
    private final Clock clock;
    private final ExecutorService pushes = Executors.newVirtualThreadPerTaskExecutor();
    private final ExecutorService updatesInOrder = Executors.newSingleThreadExecutor(Thread.ofVirtual().factory());

    CallAnnouncer(
            CallRepository calls, CallRinger ringer, CallEventPublisher publisher, AfterCommit afterCommit, Clock clock) {
        this.calls = calls;
        this.ringer = ringer;
        this.publisher = publisher;
        this.afterCommit = afterCommit;
        this.clock = clock;
    }

    void started(VoiceCall call) {
        afterCommit.run(() -> {
            handOver(updatesInOrder, call.id(), () -> publisher.changed(call));
            handOver(pushes, call.id(), () -> ringWhileWaiting(call.id()));
        });
    }

    void changed(VoiceCall call) {
        afterCommit.run(() -> {
            handOver(updatesInOrder, call.id(), () -> publisher.changed(call));
            if (endedWithoutAnAnswer(call)) {
                handOver(pushes, call.id(), () -> ringer.stopRinging(call));
            }
        });
    }

    @PreDestroy
    void close() {
        close(PATIENCE_WHEN_STOPPING);
    }

    void close(Duration patience) {
        pushes.shutdown();
        updatesInOrder.shutdown();
        finish(pushes, patience);
        finish(updatesInOrder, patience);
    }

    private void ringWhileWaiting(UUID callId) {
        var waiting = calls.findById(callId).filter(call -> call.expire(clock.instant()).status() == CallStatus.RINGING);
        if (waiting.isEmpty()) {
            return;
        }
        ringer.ring(waiting.get());
        calls.findById(callId).filter(CallAnnouncer::endedWithoutAnAnswer).ifPresent(ringer::stopRinging);
    }

    private static boolean endedWithoutAnAnswer(VoiceCall call) {
        return !call.isLive() && call.answeredAt() == null && call.endReason() != CallEndReason.REJECTED;
    }

    private static void handOver(ExecutorService executor, UUID callId, Runnable announcement) {
        try {
            executor.execute(() -> attempt(callId, announcement));
        } catch (RejectedExecutionException stopping) {
            log.warn("the backend is stopping, call {} is not announced", callId);
        }
    }

    private static void attempt(UUID callId, Runnable announcement) {
        try {
            announcement.run();
        } catch (RuntimeException failure) {
            log.warn("an announcement of call {} failed", callId, failure);
        }
    }

    private static void finish(ExecutorService executor, Duration patience) {
        try {
            if (!executor.awaitTermination(patience.toMillis(), TimeUnit.MILLISECONDS)) {
                executor.shutdownNow();
            }
        } catch (InterruptedException interrupted) {
            executor.shutdownNow();
            Thread.currentThread().interrupt();
        }
    }
}
