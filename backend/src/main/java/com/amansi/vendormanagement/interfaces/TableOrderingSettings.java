package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotNull;

public record TableOrderingSettings(@NotNull Boolean enabled) {
}
