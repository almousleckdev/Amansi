package com.amansi.cartordering.application;

import com.amansi.cartordering.application.LineView;
import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.OrderQuote;
import com.amansi.promotions.domain.PricedOrder;
import com.amansi.vendormanagement.application.PublicLocation;
import java.util.List;
import java.util.Optional;
import org.jspecify.annotations.Nullable;

record OrderServicePriced(
    Cart cart, DeliveryAddress delivery, Optional<PublicLocation> location, List<LineView> lines,
    OrderQuote quote, PricedOrder promotions, @Nullable String reason) {
}
