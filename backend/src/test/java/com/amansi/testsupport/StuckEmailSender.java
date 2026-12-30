package com.amansi.testsupport;

import com.amansi.notifications.domain.EmailMessage;
import com.amansi.notifications.domain.EmailSender;

import java.util.concurrent.CountDownLatch;
import java.util.concurrent.atomic.AtomicInteger;

public final class StuckEmailSender implements EmailSender {

    private final CountDownLatch mailServerAnswers = new CountDownLatch(1);
    private final AtomicInteger sent = new AtomicInteger();

    @Override
    public void send(EmailMessage message) {
        try {
            mailServerAnswers.await();
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
            return;
        }
        sent.incrementAndGet();
    }

    public void answer() {
        mailServerAnswers.countDown();
    }

    public int sent() {
        return sent.get();
    }
}
