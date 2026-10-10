package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.EmailMessage;
import com.amansi.notifications.domain.EmailSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

class LoggingEmailSender implements EmailSender {

    private static final Logger log = LoggerFactory.getLogger(LoggingEmailSender.class);

    @Override
    public void send(EmailMessage message) {
        log.info("email not sent, no mail server is configured: to={} subject={}", message.to(), message.subject());
    }
}
