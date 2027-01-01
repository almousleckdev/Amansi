package com.amansi.addressesgeo.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface AddressRepository {

    Optional<Address> findByIdAndCustomerId(UUID addressId, UUID customerId);

    List<Address> findByCustomerId(UUID customerId);

    List<Address> findDefaultsAfter(UUID customerId, int limit);

    int countByCustomerId(UUID customerId);

    void save(Address address);

    void delete(UUID addressId, UUID customerId);

    void lockAddressesOf(UUID customerId);
}
