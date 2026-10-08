package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.notifications.domain.PushSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

class LoggingPushSender implements PushSender {

    private static final Logger LOG = LoggerFactory.getLogger(LoggingPushSender.class);

    @Override
    public PushOutcome send(String token, PushPlatform platform, PushMessage message) {
        LOG.info("push is not configured, not sending '{}'", message.title());
        return PushOutcome.FAILED;
    }
}
