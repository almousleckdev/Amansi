package com.amansi.addressesgeo.application;

import com.amansi.addressesgeo.domain.AddressRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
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

    @Transactional(readOnly = true)
    public List<CustomerPlace> defaultPlacesAfter(UUID customerId, int limit) {
        return repository.findDefaultsAfter(customerId, limit).stream()
            .map(address -> new CustomerPlace(address.customerId(), address.pin()))
            .toList();
    }
}
