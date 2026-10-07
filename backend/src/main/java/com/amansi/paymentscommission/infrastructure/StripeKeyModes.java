package com.amansi.paymentscommission.infrastructure;

import java.util.Optional;

final class StripeKeyModes {

    private StripeKeyModes() {
    }

    static void requireSameMode(String secretKey, String publishableKey) {
        var secretMode = modeOf(secretKey);
        var publishableMode = modeOf(publishableKey);
        if (secretMode.isPresent() && publishableMode.isPresent() && secretMode.get() != publishableMode.get()) {
            throw new IllegalStateException(
                "The Stripe publishable key is a " + publishableMode.get().name().toLowerCase()
                    + " key but the secret key is a " + secretMode.get().name().toLowerCase()
                    + " key; use keys of the same mode");
        }
    }

    private static Optional<StripeKeyModesMode> modeOf(String key) {
        if (key.contains("_test_")) {
            return Optional.of(StripeKeyModesMode.TEST);
        }
        if (key.contains("_live_")) {
            return Optional.of(StripeKeyModesMode.LIVE);
        }
        return Optional.empty();
    }
}
