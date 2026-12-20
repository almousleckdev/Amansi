package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.platform.api.ConflictException;
import org.springframework.stereotype.Component;

@Component
class DeliveryTaskWriter {

    private final DeliveryTaskRepository tasks;
    private final TrackingBroadcaster tracking;

    DeliveryTaskWriter(DeliveryTaskRepository tasks, TrackingBroadcaster tracking) {
        this.tasks = tasks;
        this.tracking = tracking;
    }

    void save(DeliveryTask task) {
        var statusChanged = task.hasUnpersistedStatusChange();
        if (!tasks.save(task)) {
            throw new ConflictException("the delivery changed while it was being updated, please refresh");
        }
        if (statusChanged) {
            tracking.statusChanged(task);
        }
    }
}
