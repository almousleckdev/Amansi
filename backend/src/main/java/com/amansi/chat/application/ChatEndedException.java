package com.amansi.chat.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class ChatEndedException extends ConflictException {

    public static final String CODE = "CHAT_ENDED";
    public static final String MESSAGE = "This order has ended. You can view the chat history.";

    public ChatEndedException() {
        super(MESSAGE, CODE, Map.of());
    }
}
