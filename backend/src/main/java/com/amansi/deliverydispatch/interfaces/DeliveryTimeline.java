package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;

import java.time.Instant;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.Map;

final class DeliveryTimeline {

    private DeliveryTimeline() {
    }

    static Map<String, Instant> of(DeliveryTask task) {
        var reached = new LinkedHashMap<String, Instant>();
        Arrays.stream(DeliveryStatus.values()).forEach(status -> {
            var at = task.reachedAt(status);
            if (at != null) {
                reached.put(status.name(), at);
            }
        });
        return reached;
    }
}
