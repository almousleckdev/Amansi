package com.amansi.notifications.interfaces;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record ContactMessageRequest(
    @NotBlank @Size(max = 100) String senderName,
    @NotBlank @Email @Size(max = 254) String senderEmail,
    @Nullable @Size(max = 30) String senderPhone,
    @NotBlank @Size(max = 150) String subject,
    @NotBlank @Size(max = 4000) String body) {
}
