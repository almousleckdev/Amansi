package com.amansi.platform.realtime;

public interface SocketSessionObserver {

    void connected(SocketIdentity identity, String socketSessionId);

    void alive(SocketIdentity identity, String socketSessionId);

    void disconnected(SocketIdentity identity, String socketSessionId);
}
