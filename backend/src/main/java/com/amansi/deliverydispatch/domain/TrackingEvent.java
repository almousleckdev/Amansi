package com.amansi.deliverydispatch.domain;

import java.util.UUID;

public sealed interface TrackingEvent permits TrackingPositionEvent, TrackingStatusEvent, TrackingEndedEvent {

    UUID deliveryId();
}
