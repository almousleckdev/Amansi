package com.amansi.chat.interfaces;

import org.jspecify.annotations.Nullable;

public record ChatPartyResponse(String role, String displayName, @Nullable String avatarUrl, boolean online) {
}
