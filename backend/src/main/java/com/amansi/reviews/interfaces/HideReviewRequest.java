package com.amansi.reviews.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record HideReviewRequest(@NotBlank @Size(max = 500) String reason) {
}
