package com.amansi.catalog.interfaces;

import jakarta.validation.constraints.PositiveOrZero;

public record ReorderMenuGroupRequest(@PositiveOrZero int displayOrder) {
}
