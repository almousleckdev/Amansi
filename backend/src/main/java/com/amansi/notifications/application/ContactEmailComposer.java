package com.amansi.notifications.application;

import com.amansi.notifications.domain.EmailMessage;
import org.springframework.web.util.HtmlUtils;

class ContactEmailComposer {

    private static final String SUBJECT_PREFIX = "[Site Naddina] ";
    private static final String UNKNOWN_PHONE = "-";

    EmailMessage compose(String recipient, ContactMessage message) {
        var subject = SUBJECT_PREFIX + singleLine(message.subject());
        var phone = message.senderPhone() == null || message.senderPhone().isBlank() ? UNKNOWN_PHONE : singleLine(message.senderPhone());
        var name = singleLine(message.senderName());
        var text = "%s%nE-mail: %s%nTel: %s%n%n%s".formatted(name, message.senderEmail(), phone, message.body());
        var html = "<p><strong>%s</strong><br>E-mail: %s<br>Tel: %s</p><p style=\"white-space:pre-wrap\">%s</p>".formatted(
            HtmlUtils.htmlEscape(name), HtmlUtils.htmlEscape(message.senderEmail()), HtmlUtils.htmlEscape(phone),
            HtmlUtils.htmlEscape(message.body()));
        return new EmailMessage(recipient, subject, text, html, message.senderEmail());
    }

    private String singleLine(String value) {
        return value.replaceAll("[\\p{Cntrl}]+", " ").trim();
    }
}
