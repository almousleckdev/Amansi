package com.amansi.referrals.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record AttachRequest(@NotBlank @Size(max = 200) String token) {
}
