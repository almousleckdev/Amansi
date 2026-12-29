package com.amansi.catalog.application;

import com.amansi.sharedkernel.Money;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record PublicProductPreview(UUID id, String name, Money price, String imageUrl) {
}
