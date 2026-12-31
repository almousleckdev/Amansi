package com.amansi.deliverydispatch.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public class DeliveryOffer {

    public static final String UNAVAILABLE_CODE = "OFFER_NO_LONGER_AVAILABLE";

    private final UUID id;
    private final UUID deliveryTaskId;
    private final UUID driverId;
    private OfferStatus status;
    private final long pickupDistanceMeters;
    private final Instant offeredAt;
    private final Instant expiresAt;
    private @Nullable Instant respondedAt;

    private DeliveryOffer(
            UUID id, UUID deliveryTaskId, UUID driverId, OfferStatus status, long pickupDistanceMeters,
            Instant offeredAt, Instant expiresAt, @Nullable Instant respondedAt) {
        this.id = id;
        this.deliveryTaskId = deliveryTaskId;
        this.driverId = driverId;
        this.status = status;
        this.pickupDistanceMeters = pickupDistanceMeters;
        this.offeredAt = offeredAt;
        this.expiresAt = expiresAt;
        this.respondedAt = respondedAt;
    }

    public static DeliveryOffer make(
            UUID deliveryTaskId, UUID driverId, long pickupDistanceMeters, Instant now, Duration lifetime) {
        return new DeliveryOffer(
            UUID.randomUUID(), deliveryTaskId, driverId, OfferStatus.PENDING, pickupDistanceMeters, now,
            now.plus(lifetime), null);
    }

    public static DeliveryOffer reconstitute(
            UUID id, UUID deliveryTaskId, UUID driverId, OfferStatus status, long pickupDistanceMeters,
            Instant offeredAt, Instant expiresAt, @Nullable Instant respondedAt) {
        return new DeliveryOffer(
            id, deliveryTaskId, driverId, status, pickupDistanceMeters, offeredAt, expiresAt, respondedAt);
    }

    public boolean isOpenAt(Instant now) {
        return status == OfferStatus.PENDING && now.isBefore(expiresAt);
    }

    public boolean isAccepted() {
        return status == OfferStatus.ACCEPTED;
    }

    public void accept(Instant now) {
        requireOpen(now);
        status = OfferStatus.ACCEPTED;
        respondedAt = now;
    }

    public void decline(Instant now) {
        requireOpen(now);
        status = OfferStatus.DECLINED;
        respondedAt = now;
    }

    public void expire(Instant now) {
        if (status == OfferStatus.PENDING) {
            status = OfferStatus.EXPIRED;
            respondedAt = now;
        }
    }

    private void requireOpen(Instant now) {
        if (!isOpenAt(now)) {
            throw new ConflictException(
                "this delivery request is no longer available", UNAVAILABLE_CODE, Map.of("currentStatus", status.name()));
        }
    }

    public UUID id() {
        return id;
    }

    public UUID deliveryTaskId() {
        return deliveryTaskId;
    }

    public UUID driverId() {
        return driverId;
    }

    public OfferStatus status() {
        return status;
    }

    public long pickupDistanceMeters() {
        return pickupDistanceMeters;
    }

    public Instant offeredAt() {
        return offeredAt;
    }

    public Instant expiresAt() {
        return expiresAt;
    }

    public @Nullable Instant respondedAt() {
        return respondedAt;
    }
}
