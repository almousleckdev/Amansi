package com.amansi.wishlist.infrastructure;

import com.amansi.wishlist.domain.WishlistCustomerDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcWishlistCustomerDataEraser implements WishlistCustomerDataEraser {

    private final JdbcTemplate jdbc;

    JdbcWishlistCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.update(
            "delete from wishlist.item where customer_id = ?",
            customerId);
    }
}
