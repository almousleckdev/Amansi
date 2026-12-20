package com.amansi.testsupport;

import org.springframework.dao.PessimisticLockingFailureException;

public final class DeadlockRetry {

    static final int ATTEMPTS = 5;
    private static final long BACKOFF_MILLIS = 200;

    private DeadlockRetry() {
    }

    public static void run(Runnable action) {
        for (var attempt = 1; ; attempt++) {
            try {
                action.run();
                return;
            } catch (PessimisticLockingFailureException failure) {
                if (attempt == ATTEMPTS) {
                    throw failure;
                }
                pause(BACKOFF_MILLIS * attempt);
            }
        }
    }

    private static void pause(long millis) {
        try {
            Thread.sleep(millis);
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("interrupted while waiting to retry after a deadlock", interrupted);
        }
    }
}
