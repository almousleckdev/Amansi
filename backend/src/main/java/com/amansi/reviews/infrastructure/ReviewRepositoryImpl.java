package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.DriverFeedback;
import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class ReviewRepositoryImpl implements ReviewRepository {

    private static final String SELECT = """
        select id, order_id, visit_id, customer_id, business_id, location_id, reviewer_name, rating, food_rating,
               service_rating, atmosphere_rating, comment, created_at, driver_id, driver_rating, driver_comment, image_urls
        from reviews.review
        """;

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
                 driver_id, driver_rating, driver_comment, image_urls, visit_id, food_rating,
                 service_rating, atmosphere_rating)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            ps -> {
                ps.setObject(1, review.id());
                ps.setObject(2, review.businessId());
                ps.setObject(3, review.locationId());
                ps.setObject(4, review.customerId());
                ps.setObject(5, review.subject().orderId());
                ps.setString(6, review.reviewerName());
                ps.setInt(7, review.rating().value());
                ps.setString(8, review.comment());
                ps.setTimestamp(9, Timestamp.from(review.createdAt()));
                var driver = review.driverFeedback();
                ps.setObject(10, driver == null ? null : driver.driverId());
                ps.setObject(11, driver == null ? null : driver.rating().value(), Types.SMALLINT);
                ps.setString(12, driver == null ? null : driver.comment());
                ps.setArray(13, ps.getConnection().createArrayOf("text", review.imageUrls().toArray()));
                ps.setObject(14, review.subject().visitId());
                var marks = review.marks();
                ps.setObject(15, marks == null ? null : valueOf(marks.food()), Types.SMALLINT);
                ps.setObject(16, marks == null ? null : valueOf(marks.service()), Types.SMALLINT);
                ps.setObject(17, marks == null ? null : valueOf(marks.atmosphere()), Types.SMALLINT);
            });
    }

    @Override
    public List<Review> findByCustomer(UUID customerId) {
        return adminJdbcTemplate.query(
            SELECT + "where customer_id = ? order by created_at desc",
            (rs, rowNum) -> reviewOf(rs), customerId);
    }

    @Override
    public Optional<Review> findByOrderAndCustomer(UUID orderId, UUID customerId) {
        return adminJdbcTemplate.query(
            SELECT + "where order_id = ? and customer_id = ?",
            (rs, rowNum) -> reviewOf(rs), orderId, customerId).stream().findFirst();
    }

    private static @Nullable Integer valueOf(@Nullable Rating rating) {
        return rating == null ? null : rating.value();
    }

    private static Review reviewOf(ResultSet rs) throws SQLException {
        var driverId = rs.getObject("driver_id", UUID.class);
        var driver = driverId == null ? null : new DriverFeedback(
            driverId, new Rating(rs.getInt("driver_rating")), rs.getString("driver_comment"));
        return Review.reconstitute(
            rs.getObject("id", UUID.class), ReviewRows.subjectOf(rs), rs.getObject("customer_id", UUID.class),
            rs.getObject("business_id", UUID.class),
            rs.getObject("location_id", UUID.class), rs.getString("reviewer_name"), new Rating(rs.getInt("rating")),
            ReviewRows.marksOf(rs), rs.getString("comment"), driver, ReviewRows.imageUrlsOf(rs), rs.getTimestamp("created_at").toInstant());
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
