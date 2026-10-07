package com.amansi.platformadmin.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record CategoryRef(UUID id, String name) {
}
