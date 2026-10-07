package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotEmpty;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record ReorderCategoriesRequest(@Nullable UUID parentId, @NotEmpty List<UUID> orderedIds) {
}
