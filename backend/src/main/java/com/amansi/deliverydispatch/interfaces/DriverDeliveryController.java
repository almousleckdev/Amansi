package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import com.amansi.deliverydispatch.domain.CompletionResult;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;
import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/deliveries")
public class DriverDeliveryController {

    private static final int MAX_PAGE_SIZE = 50;

    private final DriverDeliveryService service;

    public DriverDeliveryController(DriverDeliveryService service) {
        this.service = service;
    }

    @GetMapping("/current")
    public ResponseEntity<DeliveryResponse> current() {
        return service.currentDelivery(currentDriverId())
            .map(view -> ResponseEntity.ok(DeliveryResponse.from(view)))
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    @GetMapping("/history")
    public Page<HistoryEntryResponse> history(
            @RequestParam AssignmentOutcome outcome,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.history(currentDriverId(), Set.of(outcome), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(HistoryEntryResponse::from);
    }

    @GetMapping("/{deliveryId}")
    public DeliveryResponse get(@PathVariable UUID deliveryId) {
        return DeliveryResponse.from(service.delivery(currentDriverId(), deliveryId));
    }

    @PostMapping("/{deliveryId}/advance")
    public DeliveryResponse advance(@PathVariable UUID deliveryId, @Valid @RequestBody AdvanceDeliveryRequest request) {
        return DeliveryResponse.from(service.advance(currentDriverId(), deliveryId, request.expectedStatus()));
    }

    @PostMapping("/{deliveryId}/complete")
    public DeliveryResponse complete(@PathVariable UUID deliveryId, @Valid @RequestBody CompleteDeliveryRequest request) {
        var driverId = currentDriverId();
        var result = service.complete(driverId, deliveryId, request.code());
        if (result == CompletionResult.WRONG_CODE) {
            throw new ConflictException("the delivery code is wrong", "WRONG_DELIVERY_CODE", Map.of());
        }
        if (result == CompletionResult.LOCKED) {
            throw new ConflictException(
                "too many wrong codes, contact support to finish this delivery", "DELIVERY_CODE_LOCKED", Map.of());
        }
        return DeliveryResponse.from(service.delivery(driverId, deliveryId));
    }

    @PostMapping("/{deliveryId}/release")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void release(@PathVariable UUID deliveryId, @Valid @RequestBody ReleaseDeliveryRequest request) {
        service.release(currentDriverId(), deliveryId, request.reason());
    }

    private static UUID currentDriverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
