package com.amansi.wishlist.domain;

import java.util.Set;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.UUID;

public interface WishlistRepository {

    WishlistAddOutcome addWithinLimit(WishlistItem item, int maxItems);

    boolean remove(UUID customerId, UUID businessId);

    boolean contains(UUID customerId, UUID businessId);

    Set<UUID> businessIdsOf(UUID customerId);

    long countOf(UUID customerId);

    Page<WishlistItem> pageOf(UUID customerId, PageRequest pageRequest);
}
