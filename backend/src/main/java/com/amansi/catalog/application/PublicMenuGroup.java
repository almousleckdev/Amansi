package com.amansi.catalog.application;

import java.util.List;
import java.util.UUID;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record PublicMenuGroup(UUID id, String name, List<PublicProduct> products) {
}
