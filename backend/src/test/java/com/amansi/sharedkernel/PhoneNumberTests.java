package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PhoneNumberTests {

    @Test
    void acceptsAValidE164MaliNumber() {
        var phone = PhoneNumber.of("+223701234");

        assertThat(phone.value()).isEqualTo("+223701234");
    }

    @Test
    void rejectsANumberWithoutALeadingPlus() {
        assertThatThrownBy(() -> PhoneNumber.of("223701234"))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
