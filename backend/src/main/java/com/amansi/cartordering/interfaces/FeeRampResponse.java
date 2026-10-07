package com.amansi.cartordering.interfaces;

public record FeeRampResponse(long fromMeters, long untilMetersExclusive, long feeAtStart, long feeAtEnd) {
}
