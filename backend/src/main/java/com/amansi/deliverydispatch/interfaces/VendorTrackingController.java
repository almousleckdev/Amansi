package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.TrackingTicketService;
import com.amansi.deliverydispatch.application.VendorTrackingService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/delivery-tracking")
public class VendorTrackingController {

    private final VendorTrackingService tracking;
    private final TrackingTicketService tickets;

    public VendorTrackingController(VendorTrackingService tracking, TrackingTicketService tickets) {
        this.tracking = tracking;
        this.tickets = tickets;
    }

    @GetMapping("/orders/{orderId}")
    public VendorTrackingResponse get(@PathVariable UUID orderId) {
        return VendorTrackingResponse.from(tracking.trackingOf(orderId));
    }

    @PostMapping("/ws-ticket")
    public TrackingTicketResponse ticket() {
        var staffAccountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return TrackingTicketResponse.from(tickets.issueForVendor(staffAccountId));
    }
}
