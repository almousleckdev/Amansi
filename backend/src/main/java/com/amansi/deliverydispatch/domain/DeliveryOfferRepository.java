package com.amansi.deliverydispatch.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface DeliveryOfferRepository {

    void insert(DeliveryOffer offer);

    void save(DeliveryOffer offer);

    Optional<DeliveryOffer> findByIdForUpdate(UUID id);

    Optional<DeliveryOffer> findPendingByDriver(UUID driverId, Instant now);

    boolean hasPendingFor(UUID deliveryTaskId);

    Set<UUID> driversHoldingAnOfferAmong(Collection<UUID> driverIds, Instant now);

    Set<UUID> driversOfferedTo(UUID deliveryTaskId);

    int expireDue(Instant now);

    void withdrawOthers(UUID deliveryTaskId, UUID acceptedOfferId, Instant now);

    void withdrawAll(UUID deliveryTaskId, Instant now);
}
