package com.amansi.storefront.application;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record NearbyPromotions(List<PromotedDish> nearby, List<PromotedDish> lowPrices, @Nullable Money lowPriceLimit) {
}
