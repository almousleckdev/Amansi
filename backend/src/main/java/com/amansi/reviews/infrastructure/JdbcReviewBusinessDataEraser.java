package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.ReviewBusinessDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcReviewBusinessDataEraser implements ReviewBusinessDataEraser {

    private final JdbcTemplate jdbc;

    JdbcReviewBusinessDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID businessId) {
        jdbc.update(
            "delete from reviews.platform_feedback where author_type = 'VENDOR' and business_id = ?",
            businessId);
    }
}
