package com.amansi.notifications.domain;

public interface EmailSender {
    void send(EmailMessage message);
}
