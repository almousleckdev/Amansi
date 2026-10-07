package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface DeliveryTaskRepository {

    boolean insertIfAbsent(DeliveryTask task);

    Optional<DeliveryTask> findById(UUID id);

    Optional<DeliveryTask> findByIdForUpdate(UUID id);

    Optional<DeliveryTask> findByOrderId(UUID orderId);

    Optional<DeliveryTask> findInProgressByDriver(UUID driverId);

    List<UUID> findUnassignedIds();

    Page<DeliveryTask> findByStatuses(Set<DeliveryStatus> statuses, PageRequest pageRequest);

    Page<DeliveryTask> findByBusiness(UUID businessId, PageRequest pageRequest);

    boolean save(DeliveryTask task);
}
