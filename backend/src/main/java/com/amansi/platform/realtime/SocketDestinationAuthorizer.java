package com.amansi.platform.realtime;

public interface SocketDestinationAuthorizer {

    String scope();

    boolean handlesSubscription(String destination);

    boolean handlesSend(String destination);

    boolean maySubscribe(SocketIdentity identity, String destination);
}
