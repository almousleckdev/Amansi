package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PhoneNumberTests {

    @Test
    void acceptsAValidE164MaliNumber() {
        var phone = PhoneNumber.of("+22370123456");

        assertThat(phone.value()).isEqualTo("+22370123456");
    }

    @Test
    void rejectsANumberWithoutALeadingPlus() {
        assertThatThrownBy(() -> PhoneNumber.of("22370123456"))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
