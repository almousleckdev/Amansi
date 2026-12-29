package com.amansi.driveridentity.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverApplicantDetailsTests {

    private static final LocalDate TODAY = LocalDate.of(2026, 12, 29);

    @Test
    void anApplicantTurningEighteenTodayIsAccepted() {
        var details = new DriverApplicantDetails(LocalDate.of(2008, 12, 29), null, null);

        assertThatCode(() -> details.requireAdultOn(TODAY)).doesNotThrowAnyException();
    }

    @Test
    void anApplicantOneDayYoungerThanEighteenIsRefusedWithItsOwnCode() {
        var details = new DriverApplicantDetails(LocalDate.of(2008, 12, 30), WorkType.FULL_TIME, Gender.FEMALE);

        assertThatThrownBy(() -> details.requireAdultOn(TODAY))
            .isInstanceOfSatisfying(DomainException.class, error -> assertThat(error.code()).isEqualTo("DRIVER_UNDER_AGE"));
    }

    @Test
    void aBirthDateInTheFutureIsRefused() {
        var details = new DriverApplicantDetails(TODAY.plusDays(1), null, null);

        assertThatThrownBy(() -> details.requireAdultOn(TODAY)).isInstanceOf(DomainException.class);
    }
}
