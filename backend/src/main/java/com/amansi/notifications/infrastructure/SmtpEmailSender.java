package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.EmailMessage;
import com.amansi.notifications.domain.EmailSender;
import com.amansi.platform.api.ProviderUnavailableException;
import jakarta.mail.MessagingException;
import jakarta.mail.internet.InternetAddress;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;

import java.io.UnsupportedEncodingException;

class SmtpEmailSender implements EmailSender {

    private static final String ENCODING = "UTF-8";

    private final JavaMailSender mailSender;
    private final String fromAddress;
    private final String fromName;

    SmtpEmailSender(JavaMailSender mailSender, String fromAddress, String fromName) {
        this.mailSender = mailSender;
        this.fromAddress = fromAddress;
        this.fromName = fromName;
    }

    @Override
    public void send(EmailMessage message) {
        try {
            var mime = mailSender.createMimeMessage();
            var helper = new MimeMessageHelper(mime, true, ENCODING);
            helper.setFrom(new InternetAddress(fromAddress, fromName, ENCODING));
            helper.setTo(message.to());
            if (message.replyTo() != null) {
                helper.setReplyTo(message.replyTo());
            }
            helper.setSubject(message.subject());
            helper.setText(message.textBody(), message.htmlBody());
            mailSender.send(mime);
        } catch (MessagingException | UnsupportedEncodingException | MailException failure) {
            throw new ProviderUnavailableException("the email could not be sent", failure);
        }
    }
}
