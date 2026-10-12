package com.amansi.identityinfrastructure.infrastructure;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class OtpSmsMessageComposerTests {

    private final OtpSmsMessageComposer composer = new OtpSmsMessageComposer();

    @Test
    void composesTheFrenchVerificationMessageWithTheCode() {
        assertThat(composer.compose("1234")).isEqualTo(
            "Bienvenue chez Naddina! Votre code de vérification est 1234. "
                + "Valable pendant 5 minutes. Ne le partagez avec personne.");
    }

    @Test
    void keepsLeadingZerosOfTheCode() {
        assertThat(composer.compose("0042")).contains("est 0042.");
    }
}
