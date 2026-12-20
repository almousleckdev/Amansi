package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.TrackingTicketService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/customer/delivery-tracking")
public class CustomerTrackingTicketController {

    private final TrackingTicketService tickets;

    public CustomerTrackingTicketController(TrackingTicketService tickets) {
        this.tickets = tickets;
    }

    @PostMapping("/ws-ticket")
    public TrackingTicketResponse ticket() {
        var customerId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return TrackingTicketResponse.from(tickets.issueForCustomer(customerId));
    }
}
