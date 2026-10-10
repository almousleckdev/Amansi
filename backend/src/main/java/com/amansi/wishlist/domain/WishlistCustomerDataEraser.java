package com.amansi.wishlist.domain;

import java.util.UUID;

public interface WishlistCustomerDataEraser {
    void eraseFor(UUID customerId);
}
