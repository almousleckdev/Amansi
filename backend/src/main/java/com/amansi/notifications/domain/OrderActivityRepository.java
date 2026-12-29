package com.amansi.notifications.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface OrderActivityRepository {

    void saveDevice(IphoneActivityDevice device);

    Optional<IphoneActivityDevice> deviceOf(UUID accountId);

    boolean claimStart(OrderActivity activity);

    void save(OrderActivity activity);

    Optional<OrderActivity> find(UUID orderId);

    void delete(UUID orderId);

    void deleteByToken(String token);

    void deleteByAccountId(UUID accountId);

    void deleteOlderThan(Instant moment);
}
