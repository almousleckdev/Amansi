package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record Funding(FundingParty party, @Nullable Integer platformShareBasisPoints) {

    private static final long BASIS_POINTS = 10_000;

    public Funding {
        if (party == FundingParty.SPLIT) {
            if (platformShareBasisPoints == null || platformShareBasisPoints < 1 || platformShareBasisPoints > 9_999) {
                throw new IllegalArgumentException("a split needs a platform share between 0.01% and 99.99%");
            }
        } else if (platformShareBasisPoints != null) {
            throw new IllegalArgumentException("only a split has a platform share");
        }
    }

    public static Funding platform() {
        return new Funding(FundingParty.PLATFORM, null);
    }

    public static Funding vendor() {
        return new Funding(FundingParty.VENDOR, null);
    }

    public boolean chargesRestaurant() {
        return party != FundingParty.PLATFORM;
    }

    public FundingSplit split(long amount) {
        return switch (party) {
            case PLATFORM -> new FundingSplit(amount, 0);
            case VENDOR -> new FundingSplit(0, amount);
            case SPLIT -> {
                var platform = Math.floorDiv(Math.multiplyExact(amount, (long) platformShareBasisPoints) + BASIS_POINTS / 2, BASIS_POINTS);
                yield new FundingSplit(platform, amount - platform);
            }
        };
    }
}
