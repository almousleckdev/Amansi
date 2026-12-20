package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.TrackingAudience;
import com.amansi.deliverydispatch.domain.TrackingVisibility;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class TrackingAccessService {

    private final DeliveryTaskRepository tasks;

    public TrackingAccessService(DeliveryTaskRepository tasks) {
        this.tasks = tasks;
    }

    @Transactional(readOnly = true)
    public boolean mayFollow(TrackingAudience audience, UUID partyId, UUID deliveryId) {
        return tasks.findById(deliveryId)
            .filter(task -> TrackingVisibility.mayFollow(audience, partyId, task))
            .isPresent();
    }
}
