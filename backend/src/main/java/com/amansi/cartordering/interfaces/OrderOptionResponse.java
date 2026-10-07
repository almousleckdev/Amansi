package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.interfaces.CartPriceResponse;
import java.util.UUID;

public record OrderOptionResponse(UUID id, String name, CartPriceResponse priceDelta) {
}
