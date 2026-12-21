package com.amansi.notifications.application;

import com.amansi.notifications.domain.EmailSender;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.RateLimiter;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.Locale;

@Service
public class ContactMessageService {

    static final int MAX_PER_SENDER_PER_HOUR = 3;
    static final int MAX_OVERALL_PER_HOUR = 100;
    private static final Duration WINDOW = Duration.ofHours(1);

    private final EmailSender emailSender;
    private final RateLimiter rateLimiter;
    private final ContactEmailComposer composer = new ContactEmailComposer();
    private final String recipient;

    ContactMessageService(EmailSender emailSender, RateLimiter rateLimiter, @Value("${amansi.mail.contact-recipient}") String recipient) {
        this.emailSender = emailSender;
        this.rateLimiter = rateLimiter;
        this.recipient = recipient;
    }

    public void submit(ContactMessage message) {
        var senderKey = "contact:sender:" + message.senderEmail().toLowerCase(Locale.ROOT);
        if (!rateLimiter.allowRequest(senderKey, MAX_PER_SENDER_PER_HOUR, WINDOW)
            || !rateLimiter.allowRequest("contact:overall", MAX_OVERALL_PER_HOUR, WINDOW)) {
            throw new RateLimitedException("too many messages, please try again later");
        }
        emailSender.send(composer.compose(recipient, message));
    }
}
