package com.amansi.notifications.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public interface UnreadChatCounter {

    long unreadOf(UUID accountId);
}
