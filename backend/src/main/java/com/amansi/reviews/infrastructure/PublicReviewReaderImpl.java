package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.PublicReview;
import com.amansi.reviews.domain.PublicReviewReader;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.reviews.domain.ReviewFilter;
import com.amansi.reviews.domain.VendorReply;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
class PublicReviewReaderImpl implements PublicReviewReader {

    private static final String DISTRIBUTION = """
        select location_id, rating, count(*) as total
        from reviews.review
        where location_id in (:ids) and hidden_at is null
        group by location_id, rating
        """;

    private static final String FILTERED = """
        from reviews.review r
        left join reviews.review_reply p on p.review_id = r.id
        where r.location_id = :locationId
          and r.hidden_at is null
          and r.rating between :minRating and :maxRating
          and r.created_at >= :since
        """;

    private final NamedParameterJdbcTemplate jdbc;

    PublicReviewReaderImpl(JdbcTemplate jdbcTemplate) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbcTemplate);
    }

    @Override
    public RatingSummary summaryOf(UUID locationId) {
        return summariesOf(java.util.List.of(locationId)).getOrDefault(locationId, RatingSummary.empty());
    }

    @Override
    public Map<UUID, RatingSummary> summariesOf(Collection<UUID> locationIds) {
        if (locationIds.isEmpty()) {
            return Map.of();
        }
        var countsByLocation = new HashMap<UUID, Map<Integer, Long>>();
        jdbc.query(DISTRIBUTION, new MapSqlParameterSource("ids", locationIds), rs -> {
            countsByLocation
                .computeIfAbsent((UUID) rs.getObject("location_id"), id -> new HashMap<>())
                .put(rs.getInt("rating"), rs.getLong("total"));
        });
        var summaries = new HashMap<UUID, RatingSummary>();
        countsByLocation.forEach((locationId, counts) -> summaries.put(locationId, RatingSummary.of(counts)));
        return summaries;
    }

    @Override
    public Page<PublicReview> findPage(UUID locationId, ReviewFilter filter, Instant now, PageRequest pageRequest) {
        var since = Optional.ofNullable(filter.since(now)).orElse(Instant.EPOCH);
        var params = new MapSqlParameterSource()
            .addValue("locationId", locationId)
            .addValue("minRating", filter.minRating())
            .addValue("maxRating", filter.maxRating())
            .addValue("since", Timestamp.from(since))
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var items = jdbc.query(
            "select r.id, r.customer_id, r.reviewer_name, r.rating, r.comment, r.image_urls, r.created_at, p.body, p.replied_at, p.updated_at "
                + FILTERED + " order by r.created_at desc, r.id limit :limit offset :offset",
            params,
            (rs, rowNum) -> new PublicReview(
                (UUID) rs.getObject("id"), (UUID) rs.getObject("customer_id"), rs.getString("reviewer_name"), null,
                rs.getInt("rating"),
                rs.getString("comment"), imageUrlsOf(rs), rs.getTimestamp("created_at").toInstant(),
                rs.getString("body") == null
                    ? null
                    : new VendorReply(
                        (UUID) rs.getObject("id"), rs.getString("body"), rs.getTimestamp("replied_at").toInstant(),
                        rs.getTimestamp("updated_at").toInstant())));
        var total = jdbc.queryForObject("select count(*) " + FILTERED, params, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private static java.util.List<String> imageUrlsOf(java.sql.ResultSet rs) throws java.sql.SQLException {
        var array = rs.getArray("image_urls");
        return array == null ? java.util.List.of() : java.util.List.of((String[]) array.getArray());
    }
}
