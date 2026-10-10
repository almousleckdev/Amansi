package com.amansi.chat.domain;

import org.jspecify.annotations.Nullable;

public record PartyProfile(Party party, String displayName, @Nullable String avatarUrl) {
}
