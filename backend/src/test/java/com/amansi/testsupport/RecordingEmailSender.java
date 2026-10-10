package com.amansi.testsupport;

import com.amansi.notifications.domain.EmailMessage;
import com.amansi.notifications.domain.EmailSender;

import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

public final class RecordingEmailSender implements EmailSender {

    private final List<EmailMessage> sent = new CopyOnWriteArrayList<>();

    @Override
    public void send(EmailMessage message) {
        sent.add(message);
    }

    public List<EmailMessage> sent() {
        return List.copyOf(sent);
    }

    public List<EmailMessage> sentTo(String address) {
        return sent.stream().filter(message -> message.to().equals(address)).toList();
    }
}
