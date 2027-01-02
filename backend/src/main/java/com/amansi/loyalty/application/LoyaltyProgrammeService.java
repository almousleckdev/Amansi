package com.amansi.loyalty.application;

import com.amansi.catalog.application.DishPrice;
import com.amansi.catalog.application.DishPriceQueryService;
import com.amansi.loyalty.domain.GiftDish;
import com.amansi.loyalty.domain.LoyaltyFigures;
import com.amansi.loyalty.domain.LoyaltyProgramme;
import com.amansi.loyalty.domain.LoyaltyProgrammeRepository;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class LoyaltyProgrammeService {

    private final LoyaltyProgrammeRepository programmes;
    private final DishPriceQueryService dishes;
    private final Clock clock;

    LoyaltyProgrammeService(LoyaltyProgrammeRepository programmes, DishPriceQueryService dishes, Clock clock) {
        this.programmes = programmes;
        this.dishes = dishes;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_READ)
    public ProgrammeView own() {
        return view();
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public ProgrammeView save(UUID staffAccountId, ProgrammeChange change) {
        var businessId = TenantContext.current().orElseThrow().value();
        var now = clock.instant();
        programmes.save(
            LoyaltyProgramme.saved(
                programmes.find().orElse(null), businessId, change.active(), change.visitsNeeded(),
                Money.of(change.minimumMinorUnits(), CurrencyCode.XOF),
                giftOf(dishOnSale(businessId, change.productId())), now),
            staffAccountId, now);
        return view();
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.PROMOTION_MANAGE)
    public ProgrammeView replaceDish(UUID productId, UUID replacementId) {
        var businessId = TenantContext.current().orElseThrow().value();
        var replaced = dish(businessId, productId);
        var replacement = dishOnSale(businessId, replacementId);
        if (productId.equals(replacementId) || replacement.price() < replaced.price()) {
            throw new DomainException("the new gift must cost the same or more", "GIFT_DISH_CHEAPER");
        }
        programmes.replaceDish(productId, giftOf(replacement), clock.instant());
        return view();
    }

    private ProgrammeView view() {
        var programme = programmes.find();
        return new ProgrammeView(
            programme.orElse(null), programme.isPresent() ? programmes.figures() : LoyaltyFigures.NONE);
    }

    private DishPrice dishOnSale(UUID businessId, UUID productId) {
        var dish = dish(businessId, productId);
        if (!dish.onSale() || dish.price() <= 0) {
            throw new DomainException("the gift must be a dish on sale", "GIFT_DISH_NOT_ON_SALE");
        }
        return dish;
    }

    private DishPrice dish(UUID businessId, UUID productId) {
        return dishes.of(businessId).dishes().stream()
            .filter(dish -> dish.productId().equals(productId)).findFirst()
            .orElseThrow(() -> new ResourceNotFoundException("dish not found"));
    }

    private static GiftDish giftOf(DishPrice dish) {
        return new GiftDish(dish.productId(), dish.name());
    }
}
