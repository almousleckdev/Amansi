package com.amansi.promotions.domain;

public record ApprovalPolicy(long maxPercentageBasisPoints, long maxFixedAmount, boolean requirePerCustomerLimit) {

    public boolean requiresApproval(DiscountTerms terms, boolean hasPerCustomerLimit) {
        if (requirePerCustomerLimit && !hasPerCustomerLimit) {
            return true;
        }
        return terms.isPercentage() ? terms.value() > maxPercentageBasisPoints : terms.value() > maxFixedAmount;
    }
}
