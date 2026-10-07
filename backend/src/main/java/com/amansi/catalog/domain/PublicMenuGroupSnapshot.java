package com.amansi.catalog.domain;

import java.util.List;
import java.util.UUID;

public record PublicMenuGroupSnapshot(UUID id, String name, List<PublicProductSnapshot> products) {
}
