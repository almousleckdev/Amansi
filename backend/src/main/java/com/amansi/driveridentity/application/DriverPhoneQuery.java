package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class DriverPhoneQuery {

    private final DriverAccountRepository accounts;

    public DriverPhoneQuery(DriverAccountRepository accounts) {
        this.accounts = accounts;
    }

    @Transactional(readOnly = true)
    public Optional<String> phoneNumberOf(UUID driverId) {
        return accounts.findById(driverId).map(account -> account.phoneNumber().value());
    }
}
