package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class RawPasswordTests {

    @Test
    void rejectsAPasswordShorterThanEightCharacters() {
        assertThatThrownBy(() -> RawPassword.of("short"))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessageContaining("8 characters");
    }

    @Test
    void acceptsAnEightCharacterPassword() {
        var password = RawPassword.of("password");

        assertThat(password.value()).isEqualTo("password");
    }
}
