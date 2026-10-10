package com.amansi.referrals.domain;

import java.util.UUID;

public record QualifyingOrder(UUID orderId, long foodSubtotalMinorUnits) {
}
