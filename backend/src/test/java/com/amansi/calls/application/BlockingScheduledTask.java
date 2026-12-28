package com.amansi.calls.application;

import org.springframework.scheduling.annotation.Scheduled;

import java.util.concurrent.CountDownLatch;

class BlockingScheduledTask {

    final CountDownLatch started = new CountDownLatch(1);
    final CountDownLatch release = new CountDownLatch(1);

    @Scheduled(fixedDelay = 60_000)
    void waitLikeASlowProvider() throws InterruptedException {
        started.countDown();
        release.await();
    }
}
