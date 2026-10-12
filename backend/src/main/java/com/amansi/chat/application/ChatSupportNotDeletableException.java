package com.amansi.chat.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class ChatSupportNotDeletableException extends ConflictException {

    public static final String CODE = "CHAT_SUPPORT_NOT_DELETABLE";

    public ChatSupportNotDeletableException() {
        super("The Naddina Support chat cannot be deleted.", CODE, Map.of());
    }
}
