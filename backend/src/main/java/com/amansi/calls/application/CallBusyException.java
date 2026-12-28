package com.amansi.calls.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class CallBusyException extends ConflictException {

    public static final String CODE = "CALL_BUSY";

    public CallBusyException() {
        super("one of you is already in a call", CODE, Map.of());
    }
}
