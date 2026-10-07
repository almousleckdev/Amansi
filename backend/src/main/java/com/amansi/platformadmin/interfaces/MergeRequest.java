package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotNull;
import java.util.UUID;
import org.springframework.web.bind.annotation.*;

public record MergeRequest(@NotNull UUID existingCategoryId) {
}
