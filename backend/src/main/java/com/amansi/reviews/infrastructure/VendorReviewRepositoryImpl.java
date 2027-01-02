package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.RatingSummary;
import com.amansi.reviews.domain.ReviewRef;
import com.amansi.reviews.domain.VendorReply;
import com.amansi.reviews.domain.VendorReviewFilter;
import com.amansi.reviews.domain.VendorReviewRepository;
import com.amansi.reviews.domain.VendorReviewView;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.Optional;
import java.util.UUID;

@Repository
class VendorReviewRepositoryImpl implements VendorReviewRepository {

    private static final String FROM = """
        from reviews.review r
        join vendormanagement.location l on l.id = r.location_id
        left join reviews.review_reply p on p.review_id = r.id
        where r.business_id = :businessId
        """;

    private final NamedParameterJdbcTemplate jdbc;

    VendorReviewRepositoryImpl(JdbcTemplate jdbcTemplate) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbcTemplate);
    }

    @Override
    public Page<VendorReviewView> list(UUID businessId, VendorReviewFilter filter, PageRequest pageRequest) {
        var conditions = new StringBuilder();
        var parameters = new MapSqlParameterSource()
            .addValue("businessId", businessId)
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        if (filter.rating() != null) {
            conditions.append(" and r.rating = :rating");
            parameters.addValue("rating", filter.rating());
        }
        if (filter.answered() != null) {
            conditions.append(filter.answered() ? " and p.review_id is not null" : " and p.review_id is null");
        }
        var items = jdbc.query("""
            select r.id, r.customer_id, r.location_id, l.name as location_name, r.reviewer_name, r.rating, r.visit_id, r.food_rating,
                   r.service_rating, r.atmosphere_rating, r.comment, r.created_at, r.hidden_at,
                   p.body, p.replied_at, p.updated_at,
                   exists (select 1 from reviews.review_report x
                           where x.review_id = r.id and x.reporter_type = 'VENDOR') as reported
            """ + FROM + conditions + " order by r.created_at desc, r.id limit :limit offset :offset",
            parameters,
            (rs, rowNum) -> new VendorReviewView(
                (UUID) rs.getObject("id"), (UUID) rs.getObject("customer_id"), (UUID) rs.getObject("location_id"),
                rs.getString("location_name"), rs.getString("reviewer_name"), rs.getInt("rating"), ReviewRows.kindOf(rs),
                ReviewRows.marksOf(rs), rs.getString("comment"),
                rs.getTimestamp("created_at").toInstant(), rs.getTimestamp("hidden_at") != null,
                rs.getString("body") == null
                    ? null
                    : new VendorReply(
                        (UUID) rs.getObject("id"), rs.getString("body"), rs.getTimestamp("replied_at").toInstant(),
                        rs.getTimestamp("updated_at").toInstant()),
                rs.getBoolean("reported")));
        var total = jdbc.queryForObject("select count(*) " + FROM + conditions, parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public RatingSummary summary(UUID businessId) {
        var counts = new HashMap<Integer, Long>();
        jdbc.query(
            "select rating, count(*) as total from reviews.review where business_id = :businessId and hidden_at is null group by rating",
            new MapSqlParameterSource("businessId", businessId),
            rs -> {
                counts.put(rs.getInt("rating"), rs.getLong("total"));
            });
        return RatingSummary.of(counts);
    }

    @Override
    public Optional<ReviewRef> findOwned(UUID businessId, UUID reviewId) {
        return jdbc.query(
            "select id, business_id, customer_id, hidden_at from reviews.review where id = :id and business_id = :businessId",
            new MapSqlParameterSource().addValue("id", reviewId).addValue("businessId", businessId),
            (rs, rowNum) -> new ReviewRef(
                (UUID) rs.getObject("id"), (UUID) rs.getObject("business_id"), (UUID) rs.getObject("customer_id"),
                rs.getTimestamp("hidden_at") != null)).stream().findFirst();
    }

    @Override
    public void saveReply(UUID businessId, UUID reviewId, String body, UUID repliedBy, Instant now) {
        jdbc.update("""
            insert into reviews.review_reply (review_id, business_id, body, replied_by, replied_at, updated_at)
            values (:reviewId, :businessId, :body, :repliedBy, :now, :now)
            on conflict (review_id) do update
                set body = excluded.body, replied_by = excluded.replied_by, updated_at = excluded.updated_at
            """,
            new MapSqlParameterSource()
                .addValue("reviewId", reviewId).addValue("businessId", businessId).addValue("body", body)
                .addValue("repliedBy", repliedBy).addValue("now", Timestamp.from(now)));
    }
}
