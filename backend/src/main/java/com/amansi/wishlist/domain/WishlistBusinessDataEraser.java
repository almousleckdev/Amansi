package com.amansi.wishlist.domain;

import java.util.UUID;

public interface WishlistBusinessDataEraser {
    void eraseFor(UUID businessId);
}
