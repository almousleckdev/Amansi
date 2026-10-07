package com.amansi.platformadmin.interfaces;

import com.amansi.sharedkernel.BusinessType;
import jakarta.validation.constraints.NotNull;

import java.util.Set;

public record ReplaceCategoryBusinessTypesRequest(@NotNull Set<BusinessType> businessTypes) {
}
