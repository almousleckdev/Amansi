package com.amansi.testsupport;

import org.junit.jupiter.api.Test;
import org.springframework.dao.CannotAcquireLockException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DeadlockLoserDataAccessException;

import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DeadlockRetryTests {

    @Test
    void anActionThatWorksRunsOnce() {
        var runs = new AtomicInteger();

        DeadlockRetry.run(runs::incrementAndGet);

        assertThat(runs).hasValue(1);
    }

    @Test
    void aDeadlockIsRetriedUntilTheActionSucceeds() {
        var runs = new AtomicInteger();

        DeadlockRetry.run(() -> {
            if (runs.incrementAndGet() < 3) {
                throw new DeadlockLoserDataAccessException("deadlock detected", new RuntimeException());
            }
        });

        assertThat(runs).hasValue(3);
    }

    @Test
    void aLockFailureIsRetriedToo() {
        var runs = new AtomicInteger();

        DeadlockRetry.run(() -> {
            if (runs.incrementAndGet() == 1) {
                throw new CannotAcquireLockException("lock not available");
            }
        });

        assertThat(runs).hasValue(2);
    }

    @Test
    void aDeadlockThatNeverEndsIsReportedAfterTheLastAttempt() {
        var runs = new AtomicInteger();

        assertThatThrownBy(() -> DeadlockRetry.run(() -> {
            runs.incrementAndGet();
            throw new DeadlockLoserDataAccessException("deadlock detected", new RuntimeException());
        })).isInstanceOf(DeadlockLoserDataAccessException.class);

        assertThat(runs).hasValue(DeadlockRetry.ATTEMPTS);
    }

    @Test
    void anyOtherFailureIsNotRetried() {
        var runs = new AtomicInteger();

        assertThatThrownBy(() -> DeadlockRetry.run(() -> {
            runs.incrementAndGet();
            throw new DataIntegrityViolationException("duplicate key");
        })).isInstanceOf(DataIntegrityViolationException.class);

        assertThat(runs).hasValue(1);
    }
}
