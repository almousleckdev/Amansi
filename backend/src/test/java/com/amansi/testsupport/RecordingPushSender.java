package com.amansi.testsupport;

import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.notifications.domain.PushSender;

import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

public final class RecordingPushSender implements PushSender {

    private final List<SentPush> sent = new CopyOnWriteArrayList<>();
    private volatile PushOutcome outcome = PushOutcome.DELIVERED;
    private volatile RuntimeException failure;

    @Override
    public PushOutcome send(String token, PushPlatform platform, PushMessage message) {
        if (failure != null) {
            throw failure;
        }
        sent.add(new SentPush(token, platform, message));
        return outcome;
    }

    public List<SentPush> sent() {
        return List.copyOf(sent);
    }

    public void answerWith(PushOutcome outcome) {
        this.outcome = outcome;
    }

    public void failWith(RuntimeException failure) {
        this.failure = failure;
    }

    public void reset() {
        sent.clear();
        outcome = PushOutcome.DELIVERED;
        failure = null;
    }
}
