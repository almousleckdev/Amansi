package com.amansi.deliverydispatch.interfaces;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class ContactNumbersTests {

    @Test
    void theFullNumberIsShownUntilHidingIsSwitchedOn() {
        assertThat(new ContactNumbers(false).shown("+22370000008")).isEqualTo("+22370000008");
        assertThat(new ContactNumbers(true).shown("+22370000008")).isEqualTo("7******8");
        assertThat(new ContactNumbers(true).shown(null)).isNull();
    }
}
