package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.CompletionResult;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.UUID;
import java.util.function.Supplier;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Component
class DeliveryCodeEntryRecorder {

    private final DeliveryTaskWriter writer;
    private final DeliveryCompletionRecorder completion;
    private final DispatchPolicy policy;
    private final ApplicationEventPublisher events;

    DeliveryCodeEntryRecorder(
            DeliveryTaskWriter writer, DeliveryCompletionRecorder completion, DispatchPolicy policy,
            ApplicationEventPublisher events) {
        this.writer = writer;
        this.completion = completion;
        this.policy = policy;
        this.events = events;
    }

    CompletionResult record(DeliveryTask task, UUID driverId, Instant now, Supplier<CompletionResult> codeEntry) {
        var failuresBefore = task.deliveryCodeFailures();
        var result = codeEntry.get();
        writer.save(task);
        if (result == CompletionResult.LOCKED && failuresBefore < policy.maxCodeFailures()) {
            events.publishEvent(lockedEventOf(task, driverId, now));
        }
        if (result == CompletionResult.DELIVERED) {
            completion.recordDelivered(task, now);
        }
        return result;
    }

    private DeliveryCodeLocked lockedEventOf(DeliveryTask task, UUID driverId, Instant now) {
        var dropoff = task.dropoff();
        var dropoffAddress = Stream.of(dropoff.landmark(), dropoff.street(), dropoff.neighborhood(), dropoff.city())
            .filter(part -> part != null && !part.isBlank())
            .collect(Collectors.joining(", "));
        return new DeliveryCodeLocked(
            task.id(), task.orderId(), task.orderReference(), task.businessId(), task.pickup().name(),
            task.pickup().address(), task.pickup().phoneNumber(), task.customerId(), dropoff.recipientName(),
            dropoff.recipientPhone(), dropoffAddress, driverId, task.deliveryCodeFailures(), now);
    }
}
