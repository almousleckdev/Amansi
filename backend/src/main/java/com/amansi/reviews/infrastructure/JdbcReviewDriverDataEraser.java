package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.ReviewDriverDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcReviewDriverDataEraser implements ReviewDriverDataEraser {

    private final JdbcTemplate jdbc;

    JdbcReviewDriverDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID driverId) {
        jdbc.update("delete from reviews.platform_feedback where author_type = 'DRIVER' and author_id = ?", driverId);
    }
}
