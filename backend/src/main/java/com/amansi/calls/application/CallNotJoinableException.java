package com.amansi.calls.application;

import com.amansi.platform.api.ConflictException;

import java.util.Map;

public class CallNotJoinableException extends ConflictException {

    public static final String CODE = "CALL_NOT_JOINABLE";

    public CallNotJoinableException() {
        super("this call cannot be joined", CODE, Map.of());
    }
}
