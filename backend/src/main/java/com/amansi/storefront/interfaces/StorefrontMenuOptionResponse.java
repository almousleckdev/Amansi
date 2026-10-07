package com.amansi.storefront.interfaces;

import java.util.UUID;

public record StorefrontMenuOptionResponse(UUID id, String name, StorefrontMenuPriceResponse priceDelta) {
}
