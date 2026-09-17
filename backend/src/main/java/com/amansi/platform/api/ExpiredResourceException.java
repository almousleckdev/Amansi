package com.amansi.platform.api;

public class ExpiredResourceException extends RuntimeException {

    public ExpiredResourceException(String message) {
        super(message);
    }
}
