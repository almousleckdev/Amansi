package com.amansi.calls.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class CallNotSupportedException extends ConflictException {

    public static final String CODE = "CALL_NOT_SUPPORTED";

    public CallNotSupportedException() {
        super("the phone of the other person cannot receive calls", CODE, Map.of());
    }
}
