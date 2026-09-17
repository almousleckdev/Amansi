package com.amansi.identityinfrastructure.domain;

import com.amansi.sharedkernel.PhoneNumber;

public interface OtpSender {
    void send(PhoneNumber phoneNumber, String code);
}
