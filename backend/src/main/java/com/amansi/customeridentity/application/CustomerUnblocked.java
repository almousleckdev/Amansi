package com.amansi.customeridentity.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record CustomerUnblocked(UUID customerId) {
}
