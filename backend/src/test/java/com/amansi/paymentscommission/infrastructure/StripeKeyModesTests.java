package com.amansi.paymentscommission.infrastructure;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class StripeKeyModesTests {

    @Test
    void keysOfTheSameModeAreAccepted() {
        assertThatCode(() -> StripeKeyModes.requireSameMode("sk_test_abc", "pk_test_abc")).doesNotThrowAnyException();
        assertThatCode(() -> StripeKeyModes.requireSameMode("sk_live_abc", "pk_live_abc")).doesNotThrowAnyException();
    }

    @Test
    void aLivePublishableKeyWithATestSecretKeyIsRefused() {
        assertThatThrownBy(() -> StripeKeyModes.requireSameMode("sk_test_abc", "pk_live_abc"))
            .isInstanceOf(IllegalStateException.class)
            .hasMessageContaining("live")
            .hasMessageContaining("test");
    }

    @Test
    void aTestPublishableKeyWithALiveSecretKeyIsRefused() {
        assertThatThrownBy(() -> StripeKeyModes.requireSameMode("sk_live_abc", "pk_test_abc"))
            .isInstanceOf(IllegalStateException.class);
    }

    @Test
    void aRestrictedSecretKeyCountsByItsMode() {
        assertThatThrownBy(() -> StripeKeyModes.requireSameMode("rk_test_abc", "pk_live_abc"))
            .isInstanceOf(IllegalStateException.class);
    }

    @Test
    void anUnsetKeyIsNotAMismatch() {
        assertThatCode(() -> StripeKeyModes.requireSameMode("", "pk_live_abc")).doesNotThrowAnyException();
        assertThatCode(() -> StripeKeyModes.requireSameMode("sk_test_abc", "")).doesNotThrowAnyException();
        assertThatCode(() -> StripeKeyModes.requireSameMode("", "")).doesNotThrowAnyException();
    }
}
