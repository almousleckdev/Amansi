package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.Tip;
import org.jspecify.annotations.Nullable;

public record OrderTipStatus(TipEligibility eligibility, @Nullable Tip tip) {
}
