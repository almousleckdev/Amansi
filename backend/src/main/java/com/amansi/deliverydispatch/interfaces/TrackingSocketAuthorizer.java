package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.TrackingAccessService;
import com.amansi.deliverydispatch.application.TrackingTicketService;
import com.amansi.deliverydispatch.domain.TrackingAudience;
import com.amansi.deliverydispatch.domain.TrackingTopic;
import com.amansi.platform.realtime.SocketDestinationAuthorizer;
import com.amansi.platform.realtime.SocketIdentity;
import org.springframework.stereotype.Component;

import java.util.Optional;

@Component
class TrackingSocketAuthorizer implements SocketDestinationAuthorizer {

    private final TrackingAccessService access;

    TrackingSocketAuthorizer(TrackingAccessService access) {
        this.access = access;
    }

    @Override
    public String scope() {
        return TrackingSocketScope.NAME;
    }

    @Override
    public boolean handlesSubscription(String destination) {
        return destination.startsWith(TrackingTopic.PREFIX);
    }

    @Override
    public boolean handlesSend(String destination) {
        return false;
    }

    @Override
    public boolean maySubscribe(SocketIdentity identity, String destination) {
        return audienceOf(identity)
            .flatMap(audience -> TrackingTopic.deliveryIdOf(destination)
                .map(deliveryId -> access.mayFollow(audience, identity.partyId(), deliveryId)))
            .orElse(false);
    }

    private static Optional<TrackingAudience> audienceOf(SocketIdentity identity) {
        return switch (identity.partyType()) {
            case TrackingTicketService.CUSTOMER_PARTY -> Optional.of(TrackingAudience.CUSTOMER);
            case TrackingTicketService.VENDOR_PARTY -> Optional.of(TrackingAudience.VENDOR);
            default -> Optional.empty();
        };
    }
}
