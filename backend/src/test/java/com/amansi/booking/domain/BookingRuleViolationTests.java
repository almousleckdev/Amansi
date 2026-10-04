package com.amansi.booking.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class BookingRuleViolationTests {

    @Test
    void carriesAMachineReadableCodeForEveryReason() {
        for (var reason : BookingRuleViolation.Reason.values()) {
            assertThat(new BookingRuleViolation(reason, "text").code()).isEqualTo("BOOKING_" + reason.name());
        }
    }

    @Test
    void isStillADomainRuleViolation() {
        assertThat(new BookingRuleViolation(BookingRuleViolation.Reason.SLOT_FULL, "full"))
            .isInstanceOf(DomainException.class)
            .hasMessage("full");
    }

    @Test
    void aPlainDomainExceptionKeepsTheGenericCode() {
        assertThat(new DomainException("nope").code()).isEqualTo("DOMAIN_RULE_VIOLATED");
    }
}
