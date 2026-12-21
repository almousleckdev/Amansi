package com.amansi.notifications.application;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class ContactEmailComposerTests {

    private final ContactEmailComposer composer = new ContactEmailComposer();

    private ContactMessage message(String name, String phone, String subject, String body) {
        return new ContactMessage(name, "awa@example.com", phone, subject, body);
    }

    @Test
    void theMessageGoesToTheTeamAndRepliesGoToTheVisitor() {
        var email = composer.compose("contact@naddinaexpress.com", message("Awa Traoré", "+22370000000", "Restaurant", "Bonjour"));

        assertThat(email.to()).isEqualTo("contact@naddinaexpress.com");
        assertThat(email.replyTo()).isEqualTo("awa@example.com");
        assertThat(email.subject()).isEqualTo("[Site Naddina] Restaurant");
        assertThat(email.textBody()).contains("Awa Traoré").contains("awa@example.com").contains("+22370000000").contains("Bonjour");
    }

    @Test
    void lineBreaksInTheNameAndSubjectCannotInjectHeaders() {
        var email = composer.compose("contact@naddinaexpress.com", message("Awa\r\nBcc: x@evil.test", null, "Hello\nBcc: x@evil.test", "Bonjour"));

        assertThat(email.subject()).doesNotContain("\n").doesNotContain("\r");
        assertThat(email.textBody().lines().findFirst().orElseThrow()).doesNotContain("\r");
    }

    @Test
    void theHtmlPartEscapesWhatTheVisitorTyped() {
        var email = composer.compose("contact@naddinaexpress.com", message("Awa", null, "Hi", "<script>alert(1)</script>"));

        assertThat(email.htmlBody()).doesNotContain("<script>").contains("&lt;script&gt;");
    }

    @Test
    void aMissingPhoneIsShownAsADash() {
        var email = composer.compose("contact@naddinaexpress.com", message("Awa", " ", "Hi", "Bonjour"));

        assertThat(email.textBody()).contains("Tel: -");
    }
}
