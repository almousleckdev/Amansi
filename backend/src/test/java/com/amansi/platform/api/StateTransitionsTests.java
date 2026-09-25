package com.amansi.platform.api;

import com.amansi.sharedkernel.InvalidStateTransitionException;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class StateTransitionsTests {

    @Test
    void invalidTransitionBecomesDomainException() {
        assertThatThrownBy(() -> StateTransitions.run(() -> {
            throw new InvalidStateTransitionException("cannot approve");
        }))
            .isInstanceOf(DomainException.class)
            .hasMessage("cannot approve");
    }

    @Test
    void unrelatedIllegalStateIsNotMaskedAsDomainError() {
        assertThatThrownBy(() -> StateTransitions.run(() -> {
            throw new IllegalStateException("connection pool closed");
        }))
            .isInstanceOf(IllegalStateException.class)
            .isNotInstanceOf(DomainException.class);
    }

    @Test
    void successfulTransitionCompletes() {
        assertThatCode(() -> StateTransitions.run(() -> { })).doesNotThrowAnyException();
    }
}
