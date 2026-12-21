package com.amansi.notifications.application;

import org.jspecify.annotations.Nullable;

public record ContactMessage(String senderName, String senderEmail, @Nullable String senderPhone, String subject, String body) {
}
