package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;

import java.time.Instant;
import java.util.UUID;

final class DeliveryTaskFixtures {

    static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    static final String CODE = "4821";

    private DeliveryTaskFixtures() {
    }

    static DeliveryTask newTask() {
        return DeliveryTask.create(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "AMS-ABCDEFGH", CODE,
            new PickupPoint("Le Jardin", "Rue 1, Bamako", "+22370000001", GeoPoint.of(12.6392, -8.0029)),
            new DropoffPoint(
                GeoPoint.of(12.6700, -7.9900), "blue gate", "Rue 20", "Sebenikoro", "Bamako", "3rd floor",
                "Call before arriving", "Awa Traore", "+22370000000"),
            3, 4800, Money.of(2000, CurrencyCode.XOF), Money.of(150, CurrencyCode.XOF), NOW);
    }

    static DeliveryTask assignedTask(UUID driverId) {
        var task = newTask();
        task.assignTo(driverId, NOW.plusSeconds(10));
        return task;
    }

    static DeliveryTask arrivedAtCustomer(UUID driverId) {
        var task = assignedTask(driverId);
        var step = NOW.plusSeconds(20);
        while (task.status() != DeliveryStatus.ARRIVED_AT_CUSTOMER) {
            task.advance(task.status(), step);
            step = step.plusSeconds(10);
        }
        return task;
    }
}
