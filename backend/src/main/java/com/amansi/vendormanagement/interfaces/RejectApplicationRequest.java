package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record RejectApplicationRequest(@NotBlank @Size(max = 1000) String reason, @Nullable Boolean allowResubmission) {

    public boolean resubmissionAllowed() {
        return allowResubmission == null || allowResubmission;
    }
}
