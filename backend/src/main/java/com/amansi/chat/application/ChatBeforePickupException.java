package com.amansi.chat.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class ChatBeforePickupException extends ConflictException {

    public static final String CODE = "CHAT_BEFORE_PICKUP";
    public static final String MESSAGE = "You can chat with the rider once the order has been picked up from the restaurant.";

    public ChatBeforePickupException() {
        super(MESSAGE, CODE, Map.of());
    }
}
