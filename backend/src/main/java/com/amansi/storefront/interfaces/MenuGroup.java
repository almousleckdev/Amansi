package com.amansi.storefront.interfaces;

import java.util.List;
import java.util.UUID;

public record MenuGroup(UUID id, String name, List<StorefrontMenuProductResponse> products) {
}
