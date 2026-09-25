package com.amansi.platform.api;

import com.amansi.sharedkernel.InvalidStateTransitionException;

public final class StateTransitions {

    private StateTransitions() {
    }

    public static void run(Runnable transition) {
        try {
            transition.run();
        } catch (InvalidStateTransitionException e) {
            throw new DomainException(e.getMessage());
        }
    }
}
