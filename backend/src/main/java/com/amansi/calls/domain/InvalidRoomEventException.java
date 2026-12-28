package com.amansi.calls.domain;

public class InvalidRoomEventException extends RuntimeException {

    public InvalidRoomEventException() {
        super("the room event is not signed by the voice service");
    }
}
