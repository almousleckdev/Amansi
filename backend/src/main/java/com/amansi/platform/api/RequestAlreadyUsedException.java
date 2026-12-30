package com.amansi.platform.api;

import java.util.Map;

public class RequestAlreadyUsedException extends ConflictException {

    public RequestAlreadyUsedException() {
        super("this request was already recorded with different details", "REQUEST_ALREADY_USED", Map.of());
    }
}
