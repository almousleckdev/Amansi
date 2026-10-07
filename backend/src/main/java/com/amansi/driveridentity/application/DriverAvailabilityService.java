package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverAvailability;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.InvalidStateTransitionException;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@NamedInterface
@Service
public class DriverAvailabilityService {

    private final DriverAccountRepository accounts;

    public DriverAvailabilityService(DriverAccountRepository accounts) {
        this.accounts = accounts;
    }

    @Transactional(readOnly = true)
    public DriverAvailability availabilityOf(UUID driverId) {
        return load(driverId).availability();
    }

    @Transactional
    public DriverAvailability goOnline(UUID driverId) {
        var account = loadForUpdate(driverId);
        if (account.status() != DriverAccountStatus.APPROVED) {
            throw new ConflictException(
                "this account cannot go online", "DRIVER_NOT_APPROVED", Map.of("currentStatus", account.status().name()));
        }
        if (account.availability() != DriverAvailability.ON_DELIVERY) {
            account.goOnline();
            accounts.save(account);
        }
        return account.availability();
    }

    @Transactional
    public DriverAvailability goOffline(UUID driverId) {
        var account = loadForUpdate(driverId);
        try {
            account.goOffline();
        } catch (InvalidStateTransitionException exception) {
            throw new ConflictException(
                "finish the current delivery before going offline", "DRIVER_ON_DELIVERY", Map.of());
        }
        accounts.save(account);
        return account.availability();
    }

    @Transactional
    public void claim(UUID driverId) {
        var account = loadForUpdate(driverId);
        try {
            account.claimForDelivery();
        } catch (InvalidStateTransitionException exception) {
            throw new ConflictException("the driver is not available", "DRIVER_NOT_AVAILABLE", Map.of());
        }
        accounts.save(account);
    }

    @Transactional
    public void release(UUID driverId) {
        var account = loadForUpdate(driverId);
        if (account.availability() == DriverAvailability.ON_DELIVERY) {
            account.releaseFromDelivery();
            accounts.save(account);
        }
    }

    @Transactional(readOnly = true)
    public Set<UUID> availableAmong(Collection<UUID> driverIds) {
        return accounts.findAvailableAmong(driverIds);
    }

    private DriverAccount load(UUID driverId) {
        return accounts.findById(driverId).orElseThrow(() -> new ResourceNotFoundException("driver not found"));
    }

    private DriverAccount loadForUpdate(UUID driverId) {
        return accounts.findByIdForUpdate(driverId)
            .orElseThrow(() -> new ResourceNotFoundException("driver not found"));
    }
}
