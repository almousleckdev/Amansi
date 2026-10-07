package com.amansi.catalog.application;

import com.amansi.sharedkernel.Money;
import java.util.UUID;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record PublicOption(UUID id, String name, Money priceDelta) {
}
