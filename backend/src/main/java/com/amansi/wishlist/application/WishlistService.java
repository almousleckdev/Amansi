package com.amansi.wishlist.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.storefront.application.StorefrontLocation;
import com.amansi.storefront.application.StorefrontService;
import com.amansi.vendormanagement.application.BusinessIdentityQuery;
import com.amansi.wishlist.domain.WishlistAddOutcome;
import com.amansi.wishlist.domain.WishlistItem;
import com.amansi.wishlist.domain.WishlistPolicy;
import com.amansi.wishlist.domain.WishlistRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class WishlistService {

    private static final String UNKNOWN_BUSINESS = "Restaurant";

    private final WishlistRepository wishlist;
    private final StorefrontService storefront;
    private final BusinessIdentityQuery identities;
    private final Clock clock;

    WishlistService(WishlistRepository wishlist, StorefrontService storefront, BusinessIdentityQuery identities, Clock clock) {
        this.wishlist = wishlist;
        this.storefront = storefront;
        this.identities = identities;
        this.clock = clock;
    }

    public void add(UUID customerId, UUID businessId) {
        if (wishlist.contains(customerId, businessId)) {
            return;
        }
        if (storefront.locationsOfBusinesses(List.of(businessId), null).isEmpty()) {
            throw new ResourceNotFoundException("restaurant not found");
        }
        var outcome = wishlist.addWithinLimit(new WishlistItem(customerId, businessId, clock.instant()), WishlistPolicy.MAX_ITEMS);
        if (outcome == WishlistAddOutcome.FULL) {
            throw new WishlistFullException();
        }
    }

    @Transactional
    public void remove(UUID customerId, UUID businessId) {
        wishlist.remove(customerId, businessId);
    }

    @Transactional(readOnly = true)
    public boolean isWishlisted(UUID customerId, UUID businessId) {
        return wishlist.contains(customerId, businessId);
    }

    public Page<WishlistEntry> entriesOf(UUID customerId, @Nullable GeoPoint pin, PageRequest pageRequest) {
        var page = wishlist.pageOf(customerId, pageRequest);
        var businessIds = page.items().stream().map(WishlistItem::businessId).toList();
        var primaryLocations = primaryLocationOf(businessIds, pin);
        var identityOf = identities.identitiesOf(businessIds);
        return page.map(item -> {
            var location = primaryLocations.get(item.businessId());
            var identity = identityOf.get(item.businessId());
            var name = location != null
                ? location.location().businessDisplayName()
                : identity == null ? UNKNOWN_BUSINESS : identity.displayName();
            var logo = location != null ? location.location().businessLogoUrl() : identity == null ? null : identity.logoUrl();
            return new WishlistEntry(item.businessId(), name, logo, item.createdAt(), location);
        });
    }

    private Map<UUID, StorefrontLocation> primaryLocationOf(List<UUID> businessIds, @Nullable GeoPoint pin) {
        var primary = new LinkedHashMap<UUID, StorefrontLocation>();
        storefront.locationsOfBusinesses(businessIds, pin)
            .forEach(location -> primary.putIfAbsent(location.location().businessId(), location));
        return primary;
    }
}
