package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallRole;

final class LiveKitIdentity {

    private LiveKitIdentity() {
    }

    static String of(CallRole role) {
        return switch (role) {
            case CUSTOMER -> "customer";
            case RIDER -> "rider";
        };
    }
}
