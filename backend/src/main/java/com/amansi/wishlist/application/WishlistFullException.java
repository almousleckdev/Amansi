package com.amansi.wishlist.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.wishlist.domain.WishlistPolicy;

import java.util.Map;

public class WishlistFullException extends ConflictException {

    public static final String CODE = "WISHLIST_FULL";

    public WishlistFullException() {
        super("Your wishlist is full. Remove a restaurant before adding another.", CODE,
            Map.of("maxItems", WishlistPolicy.MAX_ITEMS));
    }
}
