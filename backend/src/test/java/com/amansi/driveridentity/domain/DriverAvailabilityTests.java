package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.InvalidStateTransitionException;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverAvailabilityTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");

    private static DriverAccount approvedDriver() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000100"), NOW);
        account.approve();
        return account;
    }

    @Test
    void aNewDriverIsOffline() {
        assertThat(DriverAccount.registerViaPhone(PhoneNumber.of("+22373000101"), NOW).availability())
            .isEqualTo(DriverAvailability.OFFLINE);
    }

    @Test
    void onlyAnApprovedDriverCanGoOnline() {
        var pending = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000102"), NOW);

        assertThatThrownBy(pending::goOnline).isInstanceOf(InvalidStateTransitionException.class);
        assertThat(pending.availability()).isEqualTo(DriverAvailability.OFFLINE);
    }

    @Test
    void anApprovedDriverGoesOnlineAndOfflineAgain() {
        var driver = approvedDriver();

        driver.goOnline();
        assertThat(driver.availability()).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
        assertThat(driver.isAvailableForDelivery()).isTrue();

        driver.goOffline();
        assertThat(driver.availability()).isEqualTo(DriverAvailability.OFFLINE);
        assertThat(driver.isAvailableForDelivery()).isFalse();
    }

    @Test
    void claimingNeedsAnOnlineAvailableDriver() {
        var offline = approvedDriver();

        assertThatThrownBy(offline::claimForDelivery).isInstanceOf(InvalidStateTransitionException.class);

        offline.goOnline();
        offline.claimForDelivery();
        assertThat(offline.availability()).isEqualTo(DriverAvailability.ON_DELIVERY);
        assertThatThrownBy(offline::claimForDelivery).isInstanceOf(InvalidStateTransitionException.class);
    }

    @Test
    void aDriverOnADeliveryCannotGoOfflineOrOnline() {
        var driver = approvedDriver();
        driver.goOnline();
        driver.claimForDelivery();

        assertThatThrownBy(driver::goOffline).isInstanceOf(InvalidStateTransitionException.class);
        assertThatThrownBy(driver::goOnline).isInstanceOf(InvalidStateTransitionException.class);
    }

    @Test
    void releasingReturnsAnApprovedDriverToAvailable() {
        var driver = approvedDriver();
        driver.goOnline();
        driver.claimForDelivery();

        driver.releaseFromDelivery();

        assertThat(driver.availability()).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
    }

    @Test
    void releasingADriverWhoIsNotOnADeliveryThrows() {
        var driver = approvedDriver();
        driver.goOnline();

        assertThatThrownBy(driver::releaseFromDelivery).isInstanceOf(InvalidStateTransitionException.class);
    }

    @Test
    void suspendingAnOnlineDriverTakesThemOffline() {
        var driver = approvedDriver();
        driver.goOnline();

        driver.suspend("Repeated late deliveries.");

        assertThat(driver.availability()).isEqualTo(DriverAvailability.OFFLINE);
    }

    @Test
    void suspendingADriverOnADeliveryTakesEffectOnceTheDeliveryEnds() {
        var driver = approvedDriver();
        driver.goOnline();
        driver.claimForDelivery();

        driver.suspend("Repeated late deliveries.");

        assertThat(driver.status()).isEqualTo(DriverAccountStatus.SUSPENDED);
        assertThat(driver.availability()).isEqualTo(DriverAvailability.ON_DELIVERY);
        assertThat(driver.isAvailableForDelivery()).isFalse();

        driver.releaseFromDelivery();

        assertThat(driver.availability()).isEqualTo(DriverAvailability.OFFLINE);
    }

    @Test
    void deactivatingAndDeletingTakeAnOnlineDriverOffline() {
        var deactivated = approvedDriver();
        deactivated.goOnline();
        deactivated.deactivate("Left the platform.");
        assertThat(deactivated.availability()).isEqualTo(DriverAvailability.OFFLINE);

        var deleted = approvedDriver();
        deleted.goOnline();
        deleted.delete("Account removed.");
        assertThat(deleted.availability()).isEqualTo(DriverAvailability.OFFLINE);
    }
}
