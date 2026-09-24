package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record UpdateOwnProfileRequest(
    @Nullable @Size(max = 120) String displayName,
    @Nullable @Size(max = 254) String email,
    @Nullable @Size(max = 20) String phone) {
}
