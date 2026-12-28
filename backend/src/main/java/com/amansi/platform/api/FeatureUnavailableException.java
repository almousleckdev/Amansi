package com.amansi.platform.api;

public class FeatureUnavailableException extends RuntimeException {

    private final String code;

    public FeatureUnavailableException(String message, String code) {
        super(message);
        this.code = code;
    }

    public String code() {
        return code;
    }
}
