package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.AdminDeliveryService;
import com.amansi.deliverydispatch.application.ArrivalProofService;
import com.amansi.deliverydispatch.application.ArrivalProofView;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/deliveries")
public class AdminDeliveryController {

    private static final int MAX_PAGE_SIZE = 100;

    private final AdminDeliveryService service;
    private final ArrivalProofService arrivalProofs;

    public AdminDeliveryController(AdminDeliveryService service, ArrivalProofService arrivalProofs) {
        this.service = service;
        this.arrivalProofs = arrivalProofs;
    }

    @GetMapping
    public Page<AdminDeliveryResponse> list(
            @RequestParam(required = false, defaultValue = "") Set<DeliveryStatus> status,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(status, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(task -> AdminDeliveryResponse.from(task, service.maxCodeFailures()));
    }

    @GetMapping("/{deliveryId}")
    public AdminDeliveryResponse get(@PathVariable UUID deliveryId) {
        return AdminDeliveryResponse.from(
            service.get(deliveryId), service.maxCodeFailures());
    }

    @GetMapping("/{deliveryId}/arrival-proof")
    public ResponseEntity<ArrivalProofView> arrivalProof(@PathVariable UUID deliveryId) {
        return arrivalProofs.proofOf(deliveryId)
            .map(ResponseEntity::ok)
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    @PostMapping("/{deliveryId}/redispatch")
    public AdminDeliveryResponse redispatch(@PathVariable UUID deliveryId) {
        return AdminDeliveryResponse.from(
            service.redispatch(deliveryId), service.maxCodeFailures());
    }

    @PostMapping("/{deliveryId}/unlock-code")
    public AdminDeliveryResponse unlockCode(
            @PathVariable UUID deliveryId, @Valid @RequestBody AdminDeliveryActionRequest request) {
        return AdminDeliveryResponse.from(
            service.unlockDeliveryCode(deliveryId, request.reason().trim()), service.maxCodeFailures());
    }

    @PostMapping("/{deliveryId}/force-complete")
    public AdminDeliveryResponse forceComplete(
            @PathVariable UUID deliveryId, @Valid @RequestBody AdminDeliveryActionRequest request) {
        return AdminDeliveryResponse.from(
            service.forceComplete(deliveryId, request.reason().trim()), service.maxCodeFailures());
    }

    @PostMapping("/{deliveryId}/assign")
    public AdminDeliveryResponse assign(@PathVariable UUID deliveryId, @Valid @RequestBody AssignDriverRequest request) {
        return AdminDeliveryResponse.from(
            service.assignManually(deliveryId, request.driverId()), service.maxCodeFailures());
    }
}
