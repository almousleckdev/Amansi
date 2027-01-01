package com.amansi.promotions.application;

import com.amansi.catalog.application.DishPrice;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.promotions.domain.DishDiscount;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionDetails;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Comparator;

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
        var example = covered.stream()
            .max(Comparator.comparingLong(DishPrice::price).thenComparing(DishPrice::productId))
            .map(dish -> exampleOf(dish, details.terms()))
            .orElse(null);
        return new PromotionPreview(example, dishes.recentlyRaised(covered));
    }

    private static DishExample exampleOf(DishPrice dish, DiscountTerms terms) {
        return new DishExample(dish.name(), dish.price(), DishDiscount.on(RestaurantDishes.orderedOnce(dish), terms));
    }
}
