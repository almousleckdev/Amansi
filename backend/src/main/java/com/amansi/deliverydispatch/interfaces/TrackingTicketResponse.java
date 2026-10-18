package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.TrackingTicket;
import com.amansi.platform.realtime.RealtimeEndpoint;

public record TrackingTicketResponse(String ticket, int expiresInSeconds, String endpoint) {

    static TrackingTicketResponse from(TrackingTicket ticket) {
        return new TrackingTicketResponse(ticket.ticket(), ticket.expiresInSeconds(), RealtimeEndpoint.PATH);
    }
}
