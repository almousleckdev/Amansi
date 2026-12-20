package com.amansi.deliverydispatch.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.realtime.SocketTicket;
import com.amansi.platform.realtime.SocketTicketService;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class TrackingTicketService {

    public static final String SCOPE = "tracking";
    public static final String CUSTOMER_PARTY = "CUSTOMER";
    public static final String VENDOR_PARTY = "VENDOR";

    private final SocketTicketService tickets;

    public TrackingTicketService(SocketTicketService tickets) {
        this.tickets = tickets;
    }

    public TrackingTicket issueForCustomer(UUID customerId) {
        return toTicket(tickets.issue(SCOPE, ActorType.CUSTOMER.name(), customerId, CUSTOMER_PARTY, customerId));
    }

    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public TrackingTicket issueForVendor(UUID staffAccountId) {
        var businessId = TenantContext.current().orElseThrow(MissingTenantContextException::new).value();
        return toTicket(tickets.issue(SCOPE, ActorType.VENDOR_STAFF.name(), staffAccountId, VENDOR_PARTY, businessId));
    }

    private static TrackingTicket toTicket(SocketTicket ticket) {
        return new TrackingTicket(ticket.value(), ticket.expiresInSeconds());
    }
}
