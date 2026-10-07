package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.sharedkernel.Money;
import com.amansi.vendormanagement.application.PickupLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record OrderReadyForPickup(
    UUID orderId,
    String reference,
    UUID customerId,
    UUID businessId,
    UUID locationId,
    String pickupName,
    String pickupAddress,
    String pickupPhoneNumber,
    double pickupLatitude,
    double pickupLongitude,
    double dropoffLatitude,
    double dropoffLongitude,
    String dropoffLandmark,
    @Nullable String dropoffStreet,
    @Nullable String dropoffNeighborhood,
    @Nullable String dropoffCity,
    @Nullable String dropoffBuildingDetails,
    @Nullable String dropoffNote,
    @Nullable String recipientName,
    @Nullable String recipientPhone,
    int itemCount,
    Money deliveryFee,
    Money driverFee,
    long deliveryDistanceMeters,
    Instant readyAt) {

    public static OrderReadyForPickup of(Order order, PickupLocation pickup) {
        var delivery = order.delivery();
        return new OrderReadyForPickup(
            order.id(), order.reference(), order.customerId(), order.businessId(), order.locationId(),
            pickup.name(), pickup.address(), pickup.phoneNumber(), pickup.point().latitude(),
            pickup.point().longitude(), delivery.pin().latitude(), delivery.pin().longitude(),
            delivery.landmark(), delivery.street(), delivery.neighborhood(), delivery.city(),
            delivery.buildingDetails(), delivery.note(), delivery.recipientName(), delivery.recipientPhone(),
            order.lines().stream().mapToInt(OrderLine::quantity).sum(),
            order.quote().deliveryFee(), order.quote().driverFee(),
            order.quote().distanceMeters(), order.readyAt());
    }
}
