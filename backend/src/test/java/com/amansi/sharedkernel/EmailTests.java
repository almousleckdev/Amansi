package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class EmailTests {

    @Test
    void acceptsAValidAddress() {
        var email = Email.of("owner@amansigrill.ml");

        assertThat(email.value()).isEqualTo("owner@amansigrill.ml");
    }

    @Test
    void rejectsAnAddressWithoutAnAtSign() {
        assertThatThrownBy(() -> Email.of("not-an-email")).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void rejectsAnAddressWithoutADomain() {
        assertThatThrownBy(() -> Email.of("owner@localhost")).isInstanceOf(IllegalArgumentException.class);
    }
}
