package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DropoffPoint;
import org.jspecify.annotations.Nullable;

public record AdminDropoffResponse(
    String landmark, String address, @Nullable String note, @Nullable String recipientName,
    @Nullable String recipientPhone, double latitude, double longitude) {

    static AdminDropoffResponse from(DropoffPoint dropoff) {
        return new AdminDropoffResponse(
            dropoff.landmark(), dropoff.address(), dropoff.note(), dropoff.recipientName(), dropoff.recipientPhone(),
            dropoff.point().latitude(), dropoff.point().longitude());
    }
}
