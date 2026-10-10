package com.amansi.referrals.domain;

import java.util.Optional;
import java.util.UUID;

public interface ReferralOrderFacts {

    boolean hasOrdered(UUID customerId);

    boolean hasReceivedAnOrder(UUID customerId);

    boolean hasPaidOrderInProgress(UUID customerId);

    Optional<QualifyingOrder> firstQualifyingOrder(UUID customerId, long minimumFoodSubtotalMinorUnits);
}
