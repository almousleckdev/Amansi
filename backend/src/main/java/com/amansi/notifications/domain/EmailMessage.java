package com.amansi.notifications.domain;

import org.jspecify.annotations.Nullable;

public record EmailMessage(String to, String subject, String textBody, String htmlBody, @Nullable String replyTo) {

    public EmailMessage(String to, String subject, String textBody, String htmlBody) {
        this(to, subject, textBody, htmlBody, null);
    }
}
