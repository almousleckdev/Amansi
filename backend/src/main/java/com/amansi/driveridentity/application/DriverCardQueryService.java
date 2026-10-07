package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class DriverCardQueryService {

    private final DriverAccountRepository accounts;
    private final DriverProfileRepository profiles;

    public DriverCardQueryService(DriverAccountRepository accounts, DriverProfileRepository profiles) {
        this.accounts = accounts;
        this.profiles = profiles;
    }

    @Transactional(readOnly = true)
    public Optional<DriverCard> find(UUID driverId) {
        return accounts.findById(driverId).flatMap(account -> profiles.findByAccountId(driverId).map(profile -> {
            var personal = profile.personalInfo();
            var vehicle = profile.vehicleDetails();
            return new DriverCard(
                driverId,
                personal == null ? "" : personal.firstName(),
                personal == null ? "" : personal.lastName(),
                account.phoneNumber().value(),
                vehicle == null ? null : vehicle.vehicleType(),
                vehicle == null ? null : vehicle.plateNumber(),
                vehicle == null ? null : vehicle.color(),
                profile.documents().profilePhotoUrl());
        }));
    }
}
