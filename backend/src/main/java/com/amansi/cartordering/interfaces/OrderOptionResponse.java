package com.amansi.cartordering.interfaces;

import java.util.UUID;

public record OrderOptionResponse(UUID id, String name, CartPriceResponse priceDelta) {
}
