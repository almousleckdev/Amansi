package com.amansi.promotions.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;

class GiftRuleTests {

    @Test
    void aCouponNeverExceedsTheSmallestOrderItIsFor() {
        assertThat(new GiftTerms(1_000, 1_000).minimumOrder()).isEqualTo(1_000);
        assertThatIllegalArgumentException().isThrownBy(() -> new GiftTerms(1_000, 999));
        assertThatIllegalArgumentException().isThrownBy(() -> new GiftTerms(0, 5_000));
    }

    @Test
    void aRuleIsSwitchedOnOnlyWhenItIsComplete() {
        assertThat(new GiftRule(GiftReason.WELCOME, false, null, null).enabled()).isFalse();
        assertThatIllegalArgumentException().isThrownBy(() -> new GiftRule(GiftReason.WELCOME, true, null, null));
        assertThatIllegalArgumentException().isThrownBy(() -> new GiftRule(GiftReason.RETURN, false, new GiftTerms(500, 2_000), null));
        assertThatIllegalArgumentException().isThrownBy(() -> new GiftRule(GiftReason.RETURN, true, new GiftTerms(500, 2_000), 366));
    }

    @Test
    void aCampaignHasNoRuleOfItsOwn() {
        assertThatIllegalArgumentException().isThrownBy(() -> new GiftRule(GiftReason.CAMPAIGN, false, null, null));
    }

    @Test
    void aBudgetCoversACouponUpToTheLastFranc() {
        var budget = new CouponBudget(100_000, 99_000);

        assertThat(budget.covers(1_000)).isTrue();
        assertThat(budget.covers(1_001)).isFalse();
        assertThat(new CouponBudget(50_000, 60_000).left()).isZero();
    }
}
