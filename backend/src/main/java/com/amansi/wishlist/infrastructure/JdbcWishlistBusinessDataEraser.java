package com.amansi.wishlist.infrastructure;

import com.amansi.wishlist.domain.WishlistBusinessDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcWishlistBusinessDataEraser implements WishlistBusinessDataEraser {

    private final JdbcTemplate jdbc;

    JdbcWishlistBusinessDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID businessId) {
        jdbc.update(
            "delete from wishlist.item where business_id = ?",
            businessId);
    }
}
