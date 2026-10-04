package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.RatingSummary;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.UUID;

@Repository
class ReviewRepositoryImpl implements ReviewRepository {

    private final JdbcTemplate adminJdbcTemplate;

    ReviewRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public void save(Review review) {
        adminJdbcTemplate.update(
            """
            insert into reviews.review
                (id, business_id, location_id, customer_id, order_id, reviewer_name, rating, comment, created_at,
                 driver_id, driver_rating, driver_comment)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            ps -> {
                ps.setObject(1, review.id());
                ps.setObject(2, review.businessId());
                ps.setObject(3, review.locationId());
                ps.setObject(4, review.customerId());
                ps.setObject(5, review.orderId());
                ps.setString(6, review.reviewerName());
                ps.setInt(7, review.rating().value());
                ps.setString(8, review.comment());
                ps.setTimestamp(9, Timestamp.from(review.createdAt()));
                var driver = review.driverFeedback();
                ps.setObject(10, driver == null ? null : driver.driverId());
                ps.setObject(11, driver == null ? null : driver.rating().value(), java.sql.Types.SMALLINT);
                ps.setString(12, driver == null ? null : driver.comment());
            });
    }

    @Override
    public boolean existsForLocation(UUID locationId) {
        var count = adminJdbcTemplate.queryForObject(
            "select count(*) from reviews.review where location_id = ?", Long.class, locationId);
        return count != null && count > 0;
    }

    @Override
    public RatingSummary driverSummaryOf(UUID driverId) {
        var counts = new java.util.HashMap<Integer, Long>();
        adminJdbcTemplate.query(
            "select driver_rating, count(*) as total from reviews.review where driver_id = ? group by driver_rating",
            rs -> {
                counts.put(rs.getInt("driver_rating"), rs.getLong("total"));
            },
            driverId);
        return RatingSummary.of(counts);
    }
}
