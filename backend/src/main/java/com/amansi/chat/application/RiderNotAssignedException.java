package com.amansi.chat.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class RiderNotAssignedException extends ConflictException {

    public static final String CODE = "CHAT_RIDER_NOT_ASSIGNED";

    public RiderNotAssignedException() {
        super("A rider has not accepted this order yet.", CODE, Map.of());
    }
}
