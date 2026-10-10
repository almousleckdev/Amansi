package com.amansi.chat.domain;

public interface ChatPresence {

    boolean connected(Party party, String socketSessionId);

    boolean disconnected(Party party, String socketSessionId);

    void alive(Party party, String socketSessionId);

    boolean isOnline(Party party);
}
