package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotNull;

public record CashPolicySettings(@NotNull Boolean staffMayCollect) {
}
