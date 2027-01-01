package com.amansi.promotions.application;

import com.amansi.catalog.application.DishPrice;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.promotions.domain.DishDiscount;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionDetails;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.SetMenu;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class PromotionPreviewService {

    private final RestaurantDishes dishes;

    public PromotionPreviewService(RestaurantDishes dishes) {
        this.dishes = dishes;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public PromotionPreview preview(PromotionDetails details) {
        var businessId = VendorPromotionService.currentBusiness();
        Promotion.requireAllowed(PromotionOwner.VENDOR, businessId, details);
        dishes.requireOwn(businessId, details.selection());
        var covered = dishes.coveredBy(businessId, details.selection());
        dishes.requireDishAndFairAmount(details, covered);
        return new PromotionPreview(exampleOf(covered, details.terms()), dishes.recentlyRaised(covered));
    }

    private static @Nullable DishExample exampleOf(List<DishPrice> covered, DiscountTerms terms) {
        if (terms.kind() == DiscountKind.SET_PRICE) {
            var separately = covered.stream().mapToLong(DishPrice::price).sum();
            return new DishExample(
                covered.stream().map(DishPrice::name).collect(Collectors.joining(" + ")), separately, SetMenu.savingOn(separately, terms.value()));
        }
        return covered.stream()
            .max(Comparator.comparingLong(DishPrice::price).thenComparing(DishPrice::productId))
            .map(dish -> terms.kind() == DiscountKind.ONE_FREE
                ? new DishExample(dish.name(), 2 * dish.price(), dish.price())
                : new DishExample(dish.name(), dish.price(), DishDiscount.on(RestaurantDishes.orderedOnce(dish), terms)))
            .orElse(null);
    }
}
