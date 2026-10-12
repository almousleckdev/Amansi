package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.domain.OtpSender;
import com.amansi.sharedkernel.PhoneNumber;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

@Component
@Profile("!prod | otp-log")
@ConditionalOnProperty(name = "amansi.sms.provider", havingValue = "log", matchIfMissing = true)
public class LoggingOtpSender implements OtpSender {

    private static final Logger log = LoggerFactory.getLogger(LoggingOtpSender.class);

    @Override
    public void send(PhoneNumber phoneNumber, String code) {
        log.info("OTP for {}: {}", phoneNumber.value(), code);
    }
}
