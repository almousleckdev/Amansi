package com.amansi.deliverydispatch.domain;

public interface TrackingPublisher {

    void publish(TrackingEvent event);
}
