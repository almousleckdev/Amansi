package com.amansi.platform.api;

import java.util.Map;

public class ConflictException extends RuntimeException {

    private static final String DEFAULT_CODE = "CONFLICT";

    private final String code;
    private final Map<String, Object> properties;

    public ConflictException(String message) {
        this(message, DEFAULT_CODE, Map.of());
    }

    public ConflictException(String message, String code, Map<String, Object> properties) {
        super(message);
        this.code = code;
        this.properties = Map.copyOf(properties);
    }

    public String code() {
        return code;
    }

    public Map<String, Object> properties() {
        return properties;
    }
}
