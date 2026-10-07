package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.DriverFeedback;
import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;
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
                 driver_id, driver_rating, driver_comment, image_urls)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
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
                ps.setArray(13, ps.getConnection().createArrayOf("text", review.imageUrls().toArray()));
            });
    }

    @Override
    public List<Review> findByCustomer(UUID customerId) {
        return adminJdbcTemplate.query(
            """
            select id, order_id, business_id, location_id, reviewer_name, rating, comment, created_at, driver_id,
                   driver_rating, driver_comment, image_urls
            from reviews.review where customer_id = ? order by created_at desc
            """,
            (rs, rowNum) -> reviewOf(rs, rs.getObject("order_id", UUID.class), customerId), customerId);
    }

    @Override
    public Optional<Review> findByOrderAndCustomer(UUID orderId, UUID customerId) {
        return adminJdbcTemplate.query(
            """
            select id, business_id, location_id, reviewer_name, rating, comment, created_at, driver_id, driver_rating,
                   driver_comment, image_urls
            from reviews.review where order_id = ? and customer_id = ?
            """,
            (rs, rowNum) -> reviewOf(rs, orderId, customerId), orderId, customerId).stream().findFirst();
    }

    private static Review reviewOf(java.sql.ResultSet rs, UUID orderId, UUID customerId) throws java.sql.SQLException {
        var driverId = rs.getObject("driver_id", UUID.class);
        var driver = driverId == null ? null : new DriverFeedback(
            driverId, new Rating(rs.getInt("driver_rating")), rs.getString("driver_comment"));
        return Review.reconstitute(
            rs.getObject("id", UUID.class), orderId, customerId, rs.getObject("business_id", UUID.class),
            rs.getObject("location_id", UUID.class), rs.getString("reviewer_name"), new Rating(rs.getInt("rating")),
            rs.getString("comment"), driver, imageUrlsOf(rs), rs.getTimestamp("created_at").toInstant());
    }

    private static List<String> imageUrlsOf(java.sql.ResultSet rs) throws java.sql.SQLException {
        var array = rs.getArray("image_urls");
        return array == null ? List.of() : List.of((String[]) array.getArray());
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
            "select driver_rating, count(*) as total from reviews.review where driver_id = ? and hidden_at is null group by driver_rating",
            rs -> {
                counts.put(rs.getInt("driver_rating"), rs.getLong("total"));
            },
            driverId);
        return RatingSummary.of(counts);
    }
}
