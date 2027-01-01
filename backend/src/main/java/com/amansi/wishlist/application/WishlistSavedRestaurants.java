package com.amansi.wishlist.application;

import com.amansi.storefront.application.SavedRestaurants;
import com.amansi.wishlist.domain.WishlistRepository;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.Set;
import java.util.UUID;

@Component
class WishlistSavedRestaurants implements SavedRestaurants {

    private final WishlistRepository wishlist;

    WishlistSavedRestaurants(WishlistRepository wishlist) {
        this.wishlist = wishlist;
    }

    @Override
    @Transactional(readOnly = true)
    public Set<UUID> of(UUID customerId) {
        return wishlist.businessIdsOf(customerId);
    }
}
