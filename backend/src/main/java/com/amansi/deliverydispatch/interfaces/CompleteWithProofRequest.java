package com.amansi.deliverydispatch.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.springframework.web.multipart.MultipartFile;

public record CompleteWithProofRequest(@NotBlank @Size(max = 10) String code, @NotNull MultipartFile photo) {
}
