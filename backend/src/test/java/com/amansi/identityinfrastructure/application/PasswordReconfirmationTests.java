package com.amansi.identityinfrastructure.application;

import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.RateLimiter;
import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PasswordReconfirmationTests {

    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(4);
    private final String hash = encoder.encode("Secret123!");
    private final UUID account = UUID.randomUUID();

    private PasswordReconfirmation reconfirmation(boolean allowed) {
        RateLimiter limiter = (key, max, window) -> allowed;
        return new PasswordReconfirmation(encoder, limiter);
    }

    @Test
    void theRightPasswordPasses() {
        assertThatCode(() -> reconfirmation(true).require(account, hash, "Secret123!")).doesNotThrowAnyException();
    }

    @Test
    void aWrongPasswordIsRefusedWithTheConfirmationCode() {
        assertThatThrownBy(() -> reconfirmation(true).require(account, hash, "nope"))
            .isInstanceOfSatisfying(DomainException.class, error ->
                assertThat(error.code()).isEqualTo(PasswordReconfirmation.FAILURE_CODE));
    }

    @Test
    void aMissingOrBlankPasswordIsRefusedWhenTheAccountHasOne() {
        assertThatThrownBy(() -> reconfirmation(true).require(account, hash, null)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> reconfirmation(true).require(account, hash, "  ")).isInstanceOf(DomainException.class);
    }

    @Test
    void anAccountWithoutAPasswordNeedsNoConfirmation() {
        assertThatCode(() -> reconfirmation(true).require(account, null, null)).doesNotThrowAnyException();
    }

    @Test
    void tooManyAttemptsAreRateLimited() {
        assertThatThrownBy(() -> reconfirmation(false).require(account, hash, "Secret123!"))
            .isInstanceOf(RateLimitedException.class);
    }
}
