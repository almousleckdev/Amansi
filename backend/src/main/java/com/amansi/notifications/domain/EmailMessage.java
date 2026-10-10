package com.amansi.notifications.domain;

public record EmailMessage(String to, String subject, String textBody, String htmlBody) {
}
