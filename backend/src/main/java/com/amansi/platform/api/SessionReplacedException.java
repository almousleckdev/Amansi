package com.amansi.platform.api;

public class SessionReplacedException extends InvalidCredentialsException {

    public static final String CODE = "SESSION_REPLACED";

    public SessionReplacedException() {
        super("this session ended because the account signed in on another device");
    }
}
