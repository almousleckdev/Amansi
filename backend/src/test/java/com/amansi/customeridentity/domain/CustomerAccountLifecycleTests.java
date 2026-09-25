package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CustomerAccountLifecycleTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");
    private static final Instant LATER = Instant.parse("2024-01-02T00:00:00Z");

    private CustomerAccount newAccount() {
        return CustomerAccount.registerViaPhone(PhoneNumber.of("+22375000001"), NOW);
    }

    @Test
    void aNewAccountIsActiveWithNoStatusReason() {
        var account = newAccount();

        assertThat(account.status()).isEqualTo(CustomerAccountStatus.ACTIVE);
        assertThat(account.isActive()).isTrue();
        assertThat(account.statusReason()).isNull();
    }

    @Test
    void blockingKeepsTheTrimmedReasonAndTimestamp() {
        var account = newAccount();

        account.block("  Repeated fake orders.  ", LATER);

        assertThat(account.status()).isEqualTo(CustomerAccountStatus.BLOCKED);
        assertThat(account.statusReason()).isEqualTo("Repeated fake orders.");
        assertThat(account.statusChangedAt()).isEqualTo(LATER);
        assertThat(account.isActive()).isFalse();
    }

    @Test
    void unblockingRestoresActiveAndClearsTheReason() {
        var account = newAccount();
        account.block("Abuse", NOW);

        account.unblock(LATER);

        assertThat(account.status()).isEqualTo(CustomerAccountStatus.ACTIVE);
        assertThat(account.statusReason()).isNull();
    }

    @Test
    void deletingIsAllowedFromActiveAndBlocked() {
        var active = newAccount();
        var blocked = newAccount();
        blocked.block("Abuse", NOW);

        active.delete("Requested by the customer.", LATER);
        blocked.delete("Confirmed fraud.", LATER);

        assertThat(active.status()).isEqualTo(CustomerAccountStatus.DELETED);
        assertThat(blocked.status()).isEqualTo(CustomerAccountStatus.DELETED);
        assertThat(blocked.statusReason()).isEqualTo("Confirmed fraud.");
    }

    @Test
    void blockingAndDeletingRequireAReason() {
        var account = newAccount();

        assertThatThrownBy(() -> account.block(" ", NOW)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> account.delete(null, NOW)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> account.block("x".repeat(CustomerAccount.MAX_REASON_LENGTH + 1), NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(account.status()).isEqualTo(CustomerAccountStatus.ACTIVE);
    }

    @Test
    void invalidTransitionsAreRefused() {
        var account = newAccount();

        assertThatThrownBy(() -> account.unblock(NOW)).isInstanceOf(IllegalStateException.class);

        account.block("Abuse", NOW);
        assertThatThrownBy(() -> account.block("Again", NOW)).isInstanceOf(IllegalStateException.class);

        account.delete("Final", NOW);
        assertThatThrownBy(() -> account.unblock(NOW)).isInstanceOf(IllegalStateException.class);
        assertThatThrownBy(() -> account.delete("Again", NOW)).isInstanceOf(IllegalStateException.class);
    }
}
