package com.amansi.notifications.application;

import com.amansi.vendormanagement.application.VendorApplicationRejected;
import com.amansi.vendormanagement.application.VendorApplicationSubmitted;
import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class VendorEmailComposerTests {

    private final VendorEmailComposer composer = new VendorEmailComposer("https://panel.amansi.test", "help@amansi.test");

    @Test
    void theSubmittedEmailIsBilingualAndLinksToTheDashboard() {
        var message = composer.submitted(new VendorApplicationSubmitted(UUID.randomUUID(), "Chez Awa", "awa@example.com"));

        assertThat(message.to()).isEqualTo("awa@example.com");
        assertThat(message.textBody()).contains("Nous avons reçu votre candidature").contains("We received your application");
        assertThat(message.htmlBody()).contains("href=\"https://panel.amansi.test\"");
    }

    @Test
    void theRejectionReasonIsEscapedInTheHtml() {
        var message = composer.rejected(new VendorApplicationRejected(
            UUID.randomUUID(), "Chez <Awa>", "awa@example.com", "<script>alert(1)</script>", true));

        assertThat(message.htmlBody()).doesNotContain("<script>").contains("&lt;script&gt;");
        assertThat(message.htmlBody()).contains("Chez &lt;Awa&gt;");
        assertThat(message.textBody()).contains("<script>alert(1)</script>");
    }

    @Test
    void aFinalRejectionPointsToSupportInsteadOfTheDashboard() {
        var message = composer.rejected(new VendorApplicationRejected(
            UUID.randomUUID(), "Chez Awa", "awa@example.com", "Fraud", false));

        assertThat(message.textBody()).contains("help@amansi.test").doesNotContain("https://panel.amansi.test");
    }

    @Test
    void withoutAPanelUrlTheEmailHasNoButton() {
        var bare = new VendorEmailComposer("", "help@amansi.test");

        var message = bare.submitted(new VendorApplicationSubmitted(UUID.randomUUID(), "Chez Awa", "awa@example.com"));

        assertThat(message.htmlBody()).doesNotContain("<a href");
    }
}
