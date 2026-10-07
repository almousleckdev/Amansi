package com.amansi.cartordering.interfaces;

import java.util.UUID;

public record CartLocationResponse(UUID id, String name, String businessDisplayName) {
}
