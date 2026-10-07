package com.amansi.catalog.domain;

import java.util.List;
import java.util.UUID;

public record PublicOptionGroupSnapshot(
    UUID id, String name, boolean required, int minSelections, int maxSelections,
    List<PublicOptionSnapshot> options) {
}
