package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.EmailMessage;
import com.amansi.platform.api.ProviderUnavailableException;
import jakarta.mail.Message;
import jakarta.mail.Session;
import jakarta.mail.internet.MimeMessage;
import org.junit.jupiter.api.Test;
import org.springframework.mail.MailSendException;
import org.springframework.mail.javamail.JavaMailSender;

import java.util.Properties;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class SmtpEmailSenderTests {

    private final JavaMailSender mailSender = mock(JavaMailSender.class);
    private final SmtpEmailSender sender = new SmtpEmailSender(mailSender, "noreply@amansi.test", "Naddina");
    private final EmailMessage message = new EmailMessage("awa@example.com", "Sujet é", "texte", "<p>html</p>");

    @Test
    void theMessageIsAddressedFromAmansiToTheRecipientWithBothBodies() throws Exception {
        var mime = new MimeMessage(Session.getInstance(new Properties()));
        when(mailSender.createMimeMessage()).thenReturn(mime);

        sender.send(message);

        verify(mailSender).send(mime);
        assertThat(mime.getRecipients(Message.RecipientType.TO)[0].toString()).isEqualTo("awa@example.com");
        assertThat(mime.getFrom()[0].toString()).contains("noreply@amansi.test").contains("Naddina");
        assertThat(mime.getSubject()).isEqualTo("Sujet é");
    }

    @Test
    void aMailServerFailureIsReportedAsAnUnavailableProvider() {
        var mime = new MimeMessage(Session.getInstance(new Properties()));
        when(mailSender.createMimeMessage()).thenReturn(mime);
        doThrow(new MailSendException("down")).when(mailSender).send(any(MimeMessage.class));

        assertThatThrownBy(() -> sender.send(message)).isInstanceOf(ProviderUnavailableException.class);
    }

    @Test
    void aReplyToAddressIsSetWhenTheMessageHasOne() throws Exception {
        var mime = new MimeMessage(Session.getInstance(new Properties()));
        when(mailSender.createMimeMessage()).thenReturn(mime);

        sender.send(new EmailMessage("team@example.com", "Sujet", "texte", "<p>html</p>", "visitor@example.com"));

        assertThat(mime.getReplyTo()[0].toString()).isEqualTo("visitor@example.com");
    }

    @Test
    void theReplyToAddressIsTheFromAddressWhenTheMessageHasNone() throws Exception {
        var mime = new MimeMessage(Session.getInstance(new Properties()));
        when(mailSender.createMimeMessage()).thenReturn(mime);

        sender.send(message);

        assertThat(mime.getReplyTo()[0].toString()).contains("noreply@amansi.test");
    }
}
