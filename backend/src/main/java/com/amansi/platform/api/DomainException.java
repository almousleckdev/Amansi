package com.amansi.platform.api;

public class DomainException extends RuntimeException {

    public static final String DEFAULT_CODE = "DOMAIN_RULE_VIOLATED";

    private final String code;

    public DomainException(String message) {
        this(message, DEFAULT_CODE);
    }

    public DomainException(String message, String code) {
        super(message);
        this.code = code;
    }

    public String code() {
        return code;
    }
}
