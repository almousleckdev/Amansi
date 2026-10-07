package com.amansi.catalog.domain;

import com.amansi.sharedkernel.Money;
import java.util.UUID;

public record PublicOptionSnapshot(UUID id, String name, Money priceDelta) {
}
