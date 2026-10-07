package com.amansi.platformadmin.infrastructure;

import java.time.Instant;
import java.util.UUID;

record RoleRow(UUID id, String name, String description, Instant createdAt) {
}
