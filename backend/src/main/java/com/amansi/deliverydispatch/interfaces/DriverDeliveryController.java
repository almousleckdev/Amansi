package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.ArrivalProofService;
import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/deliveries")
public class DriverDeliveryController {

    private static final int MAX_PAGE_SIZE = 50;

    private final DriverDeliveryService service;
    private final ArrivalProofService arrivalProofs;
    private final CompletionFailureTranslator completionFailures;
    private final ContactNumbers numbers;

    public DriverDeliveryController(
            DriverDeliveryService service, ArrivalProofService arrivalProofs,
            CompletionFailureTranslator completionFailures, ContactNumbers numbers) {
        this.service = service;
        this.arrivalProofs = arrivalProofs;
        this.completionFailures = completionFailures;
        this.numbers = numbers;
    }

    @GetMapping("/current")
    public ResponseEntity<DeliveryResponse> current() {
        return service.currentDelivery(currentDriverId())
            .map(view -> ResponseEntity.ok(DeliveryResponse.from(view, numbers)))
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
        return DeliveryResponse.from(service.delivery(currentDriverId(), deliveryId), numbers);
    }

    @DeleteMapping("/{deliveryId}/history")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeFromHistory(@PathVariable UUID deliveryId) {
        service.removeFromHistory(currentDriverId(), deliveryId);
    }

    @PostMapping("/{deliveryId}/advance")
    public DeliveryResponse advance(@PathVariable UUID deliveryId, @Valid @RequestBody AdvanceDeliveryRequest request) {
        return DeliveryResponse.from(service.advance(currentDriverId(), deliveryId, request.expectedStatus()), numbers);
    }

    @PostMapping("/{deliveryId}/complete")
    public DeliveryResponse complete(@PathVariable UUID deliveryId, @Valid @RequestBody CompleteDeliveryRequest request) {
        var driverId = currentDriverId();
        var result = service.complete(driverId, deliveryId, request.code());
        completionFailures.requireDelivered(result);
        return DeliveryResponse.from(service.delivery(driverId, deliveryId), numbers);
    }

    @PostMapping(path = "/{deliveryId}/complete-with-proof", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public DeliveryResponse completeWithProof(
            @PathVariable UUID deliveryId, @Valid @ModelAttribute CompleteWithProofRequest request) {
        var driverId = currentDriverId();
        completionFailures.requireDelivered(
            arrivalProofs.completeWithProof(driverId, deliveryId, request.code(), request.photo()));
        return DeliveryResponse.from(service.delivery(driverId, deliveryId), numbers);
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
