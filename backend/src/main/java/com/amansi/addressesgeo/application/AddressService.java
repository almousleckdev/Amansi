package com.amansi.addressesgeo.application;

import com.amansi.addressesgeo.domain.Address;
import com.amansi.addressesgeo.domain.Gender;
import com.amansi.addressesgeo.domain.AddressRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

@Service
public class AddressService {

    private final AddressRepository repository;
    private final Clock clock;
    private final int maxPerCustomer;

    public AddressService(
            AddressRepository repository, Clock clock,
            @Value("${amansi.addresses.max-per-customer:10}") int maxPerCustomer) {
        this.repository = repository;
        this.clock = clock;
        this.maxPerCustomer = maxPerCustomer;
    }

    @Transactional
    public Address create(
            UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            String recipientName, String recipientPhone, @Nullable Gender recipientGender, @Nullable String street,
            @Nullable String neighborhood, @Nullable String city, @Nullable String buildingDetails) {
        repository.lockAddressesOf(customerId);
        var existing = repository.countByCustomerId(customerId);
        if (existing >= maxPerCustomer) {
            throw new ConflictException("a customer may save at most " + maxPerCustomer + " addresses");
        }
        var address = Address.create(
            customerId, label, pin, landmark, deliveryNote, recipientName, recipientPhone, recipientGender, street,
            neighborhood, city, buildingDetails, existing == 0, now());
        repository.save(address);
        return address;
    }

    @Transactional(readOnly = true)
    public List<Address> list(UUID customerId) {
        return repository.findByCustomerId(customerId);
    }

    @Transactional(readOnly = true)
    public Address get(UUID customerId, UUID addressId) {
        return repository.findByIdAndCustomerId(addressId, customerId).orElseThrow(AddressService::notFound);
    }

    @Transactional
    public Address update(
            UUID customerId, UUID addressId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            String recipientName, String recipientPhone, @Nullable Gender recipientGender, @Nullable String street,
            @Nullable String neighborhood, @Nullable String city, @Nullable String buildingDetails) {
        repository.lockAddressesOf(customerId);
        var address = repository.findByIdAndCustomerId(addressId, customerId).orElseThrow(AddressService::notFound);
        address.edit(
            label, pin, landmark, deliveryNote, recipientName, recipientPhone, recipientGender, street, neighborhood,
            city, buildingDetails, now());
        repository.save(address);
        return address;
    }

    @Transactional
    public Address makeDefault(UUID customerId, UUID addressId) {
        repository.lockAddressesOf(customerId);
        var addresses = repository.findByCustomerId(customerId);
        var target = addresses.stream()
            .filter(address -> address.id().equals(addressId))
            .findFirst()
            .orElseThrow(AddressService::notFound);
        addresses.stream()
            .filter(address -> address.isDefault() && !address.id().equals(addressId))
            .forEach(previous -> {
                previous.clearDefault();
                repository.save(previous);
            });
        target.markDefault(now());
        repository.save(target);
        return target;
    }

    @Transactional
    public void delete(UUID customerId, UUID addressId) {
        repository.lockAddressesOf(customerId);
        var addresses = repository.findByCustomerId(customerId);
        var target = addresses.stream()
            .filter(address -> address.id().equals(addressId))
            .findFirst()
            .orElseThrow(AddressService::notFound);
        repository.delete(target.id(), customerId);
        if (target.isDefault()) {
            addresses.stream()
                .filter(address -> !address.id().equals(addressId))
                .findFirst()
                .ifPresent(next -> {
                    next.markDefault(now());
                    repository.save(next);
                });
        }
    }

    private Instant now() {
        return clock.instant().truncatedTo(ChronoUnit.MICROS);
    }

    private static ResourceNotFoundException notFound() {
        return new ResourceNotFoundException("address not found");
    }
}
