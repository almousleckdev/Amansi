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
    void aHiddenNumberKeepsOnlyTheFirstAndLastLocalDigit() {
        assertThat(PhoneNumber.hidden("+22370000008")).isEqualTo("7******8");
        assertThat(PhoneNumber.hidden("+33612345679")).isEqualTo("3******9");
    }

    @Test
    void hidingNeverFailsAndNeverShowsAShortNumber() {
        assertThat(PhoneNumber.hidden(null)).isNull();
        assertThat(PhoneNumber.hidden("")).isEqualTo("******");
        assertThat(PhoneNumber.hidden("+22312")).isEqualTo("******");
    }

    @Test
    void rejectsANumberWithoutALeadingPlus() {
        assertThatThrownBy(() -> PhoneNumber.of("223701234"))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
