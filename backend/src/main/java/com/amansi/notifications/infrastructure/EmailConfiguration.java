package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.EmailSender;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.mail.javamail.JavaMailSenderImpl;

import java.util.Properties;

@Configuration
class EmailConfiguration {

    private static final int TIMEOUT_MILLIS = 10_000;

    @Bean
    EmailSender emailSender(
            @Value("${amansi.mail.host:}") String host,
            @Value("${amansi.mail.port:587}") int port,
            @Value("${amansi.mail.username:}") String username,
            @Value("${amansi.mail.password:}") String password,
            @Value("${amansi.mail.from-address:}") String fromAddress,
            @Value("${amansi.mail.from-name:Naddina}") String fromName) {
        if (host.isBlank()) {
            return new LoggingEmailSender();
        }
        var sender = new JavaMailSenderImpl();
        sender.setHost(host);
        sender.setPort(port);
        sender.setUsername(username);
        sender.setPassword(password.replace(" ", ""));
        sender.setDefaultEncoding("UTF-8");
        sender.setJavaMailProperties(smtpProperties());
        return new SmtpEmailSender(sender, fromAddress.isBlank() ? username : fromAddress, fromName);
    }

    private static Properties smtpProperties() {
        var properties = new Properties();
        properties.put("mail.smtp.auth", "true");
        properties.put("mail.smtp.starttls.enable", "true");
        properties.put("mail.smtp.starttls.required", "true");
        properties.put("mail.smtp.connectiontimeout", TIMEOUT_MILLIS);
        properties.put("mail.smtp.timeout", TIMEOUT_MILLIS);
        properties.put("mail.smtp.writetimeout", TIMEOUT_MILLIS);
        return properties;
    }
}
