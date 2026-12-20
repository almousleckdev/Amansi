package com.amansi.platform.realtime;

final class StubSocketDestinationAuthorizer implements SocketDestinationAuthorizer {

    static final String TOPIC = "/topic/stub.";
    static final String APPLICATION = "/app/stub/";

    private final String scope;
    private final boolean permits;

    StubSocketDestinationAuthorizer(String scope, boolean permits) {
        this.scope = scope;
        this.permits = permits;
    }

    @Override
    public String scope() {
        return scope;
    }

    @Override
    public boolean handlesSubscription(String destination) {
        return destination.startsWith(TOPIC);
    }

    @Override
    public boolean handlesSend(String destination) {
        return destination.startsWith(APPLICATION);
    }

    @Override
    public boolean maySubscribe(SocketIdentity identity, String destination) {
        return permits;
    }
}
