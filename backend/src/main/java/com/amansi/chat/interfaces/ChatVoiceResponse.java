package com.amansi.chat.interfaces;

import java.util.UUID;

public record ChatVoiceResponse(UUID voiceId, String url, long durationMs) {
}
