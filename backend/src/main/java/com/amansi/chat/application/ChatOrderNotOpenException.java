package com.amansi.chat.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class ChatOrderNotOpenException extends ConflictException {

    public static final String CODE = "CHAT_ORDER_NOT_OPEN";

    public ChatOrderNotOpenException() {
        super("This order is not open for chat.", CODE, Map.of());
    }
}
