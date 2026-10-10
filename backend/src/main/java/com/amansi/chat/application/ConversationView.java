package com.amansi.chat.application;

import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.PartyProfile;
import org.jspecify.annotations.Nullable;

public record ConversationView(
    Conversation conversation,
    PartyProfile counterpart,
    boolean counterpartOnline,
    @Nullable Message lastMessage,
    long unread,
    ChatAccess access) {
}
