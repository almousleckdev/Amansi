package com.amansi.chat.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record CallCounterpart(String displayName, @Nullable String avatarUrl, @Nullable String hiddenPhoneNumber) {
}
