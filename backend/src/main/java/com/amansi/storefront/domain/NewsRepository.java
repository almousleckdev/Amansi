package com.amansi.storefront.domain;

import java.time.Instant;
import java.util.UUID;

public interface NewsRepository {

    NewsHistory historyOf(UUID customerId);

    void record(UUID customerId, SentNews news);

    boolean isSwitchedOff(UUID customerId);

    void switchOff(UUID customerId, Instant now);

    void switchOn(UUID customerId);

    void eraseFor(UUID customerId);
}
