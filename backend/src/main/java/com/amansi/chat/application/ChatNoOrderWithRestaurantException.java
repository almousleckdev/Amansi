package com.amansi.chat.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class ChatNoOrderWithRestaurantException extends ConflictException {

    public static final String CODE = "CHAT_NO_ORDER";
    public static final String MESSAGE = "Place an order to chat with this restaurant.";

    public ChatNoOrderWithRestaurantException() {
        super(MESSAGE, CODE, Map.of());
    }
}
