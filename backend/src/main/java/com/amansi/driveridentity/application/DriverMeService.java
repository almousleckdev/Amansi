package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.platform.api.AccountNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class DriverMeService {

    private final DriverAccountRepository accounts;
    private final DriverProfileRepository profiles;

    public DriverMeService(DriverAccountRepository accounts, DriverProfileRepository profiles) {
        this.accounts = accounts;
        this.profiles = profiles;
    }

    @Transactional(readOnly = true)
    public DriverMeView of(UUID driverId) {
        var account = accounts.findById(driverId).orElseThrow(() -> new AccountNotFoundException(driverId.toString()));
        var profile = profiles.findByAccountId(driverId);
        var personal = profile.map(found -> found.personalInfo()).orElse(null);
        var vehicle = profile.map(found -> found.vehicleDetails()).orElse(null);
        var photo = profile.map(found -> found.documents().profilePhotoUrl()).orElse(null);
        return new DriverMeView(
            driverId, account.phoneNumber().value(), personal == null ? null : personal.firstName(),
            personal == null ? null : personal.lastName(), account.status(), account.availability(),
            vehicle == null ? null : vehicle.vehicleType(), vehicle == null ? null : vehicle.plateNumber(),
            vehicle == null ? null : vehicle.color(), photo);
    }
}
