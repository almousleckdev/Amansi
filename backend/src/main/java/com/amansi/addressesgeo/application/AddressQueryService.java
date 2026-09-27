package com.amansi.addressesgeo.application;

import com.amansi.addressesgeo.domain.AddressRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class AddressQueryService {

    private final AddressRepository repository;

    public AddressQueryService(AddressRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public Optional<AddressSnapshot> find(UUID customerId, UUID addressId) {
        return repository.findByIdAndCustomerId(addressId, customerId)
            .map(address -> new AddressSnapshot(
                address.label(), address.pin().latitude(), address.pin().longitude(), address.landmark(),
                address.deliveryNote(), address.street(), address.neighborhood(), address.city(),
                address.buildingDetails()));
    }

    public record AddressSnapshot(
        String label, double latitude, double longitude, String landmark, @Nullable String deliveryNote,
        @Nullable String street, @Nullable String neighborhood, @Nullable String city,
        @Nullable String buildingDetails) {
    }
}
