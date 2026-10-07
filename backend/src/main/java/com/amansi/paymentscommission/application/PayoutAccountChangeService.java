package com.amansi.paymentscommission.application;

import com.amansi.driveridentity.application.DriverPhoneQuery;
import com.amansi.identityinfrastructure.application.OtpService;
import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.paymentscommission.domain.DriverPayoutAccount;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class PayoutAccountChangeService {

    private final OtpService otp;
    private final DriverPhoneQuery drivers;
    private final DriverPayoutAccountService accounts;

    public PayoutAccountChangeService(OtpService otp, DriverPhoneQuery drivers, DriverPayoutAccountService accounts) {
        this.otp = otp;
        this.drivers = drivers;
        this.accounts = accounts;
    }

    public void sendVerificationCode(UUID driverId) {
        otp.requestOtp(phoneOf(driverId), OtpPurpose.DRIVER_PAYOUT_ACCOUNT_CHANGE);
    }

    public DriverPayoutAccount change(UUID driverId, String accountReference, String verificationCode) {
        otp.verifyOtp(phoneOf(driverId), OtpPurpose.DRIVER_PAYOUT_ACCOUNT_CHANGE, verificationCode);
        return accounts.save(driverId, accountReference);
    }

    private PhoneNumber phoneOf(UUID driverId) {
        return drivers.phoneNumberOf(driverId)
            .map(PhoneNumber::of)
            .orElseThrow(() -> new ResourceNotFoundException("driver not found"));
    }
}
