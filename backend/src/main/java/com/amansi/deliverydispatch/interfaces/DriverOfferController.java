package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/offers")
public class DriverOfferController {

    private final DriverDeliveryService deliveries;
    private final DispatchService dispatch;
    private final ContactNumbers numbers;

    public DriverOfferController(DriverDeliveryService deliveries, DispatchService dispatch, ContactNumbers numbers) {
        this.deliveries = deliveries;
        this.dispatch = dispatch;
        this.numbers = numbers;
    }

    @GetMapping("/current")
    public ResponseEntity<OfferResponse> current() {
        return deliveries.currentOffer(currentDriverId())
            .map(view -> ResponseEntity.ok(OfferResponse.from(view)))
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    @PostMapping("/{offerId}/accept")
    public DeliveryResponse accept(@PathVariable UUID offerId) {
        var driverId = currentDriverId();
        var task = dispatch.acceptOffer(driverId, offerId);
        return DeliveryResponse.from(deliveries.delivery(driverId, task.id()), numbers);
    }

    @PostMapping("/{offerId}/decline")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void decline(@PathVariable UUID offerId) {
        dispatch.declineOffer(currentDriverId(), offerId);
    }

    private static UUID currentDriverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
