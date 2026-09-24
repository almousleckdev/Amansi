package com.amansi.platform.api;

public final class StateTransitions {

    private StateTransitions() {
    }

    public static void run(Runnable transition) {
        try {
            transition.run();
        } catch (IllegalStateException e) {
            throw new DomainException(e.getMessage());
        }
    }
}
