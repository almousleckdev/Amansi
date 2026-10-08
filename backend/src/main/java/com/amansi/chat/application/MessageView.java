package com.amansi.chat.application;

import com.amansi.chat.domain.Message;
import org.jspecify.annotations.Nullable;

public record MessageView(Message message, boolean mine, @Nullable MessageStatus status) {
}
