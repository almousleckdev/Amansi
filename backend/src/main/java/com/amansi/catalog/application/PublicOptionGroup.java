package com.amansi.catalog.application;

import java.util.List;
import java.util.UUID;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record PublicOptionGroup(
    UUID id, String name, boolean required, int minSelections, int maxSelections, List<PublicOption> options) {
}
