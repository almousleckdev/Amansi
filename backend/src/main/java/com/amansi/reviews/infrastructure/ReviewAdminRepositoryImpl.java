package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.AdminReviewFilter;
import com.amansi.reviews.domain.AdminReviewView;
import com.amansi.reviews.domain.ReportReason;
import com.amansi.reviews.domain.ReportStatus;
import com.amansi.reviews.domain.ReporterType;
import com.amansi.reviews.domain.ReviewAdminRepository;
import com.amansi.reviews.domain.ReviewRef;
import com.amansi.reviews.domain.ReviewReport;
import com.amansi.reviews.domain.ReviewReportView;
import com.amansi.reviews.domain.ReviewVisibility;
import com.amansi.reviews.domain.VendorReply;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@Repository
class ReviewAdminRepositoryImpl implements ReviewAdminRepository {

    private static final String REVIEW_FROM = """
        from reviews.review r
        join vendormanagement.business b on b.id = r.business_id
        join vendormanagement.location l on l.id = r.location_id
        left join reviews.review_reply p on p.review_id = r.id
        where true
        """;

    private static final RowMapper<ReviewReport> REPORT = (rs, rowNum) -> new ReviewReport(
        (UUID) rs.getObject("id"), (UUID) rs.getObject("review_id"), (UUID) rs.getObject("business_id"),
        ReporterType.valueOf(rs.getString("reporter_type")), (UUID) rs.getObject("reporter_id"),
        ReportReason.valueOf(rs.getString("reason")), rs.getString("details"), ReportStatus.valueOf(rs.getString("status")),
        rs.getTimestamp("created_at").toInstant(), instantOf(rs.getTimestamp("resolved_at")),
        (UUID) rs.getObject("resolved_by"), rs.getString("resolution_note"));

    private final NamedParameterJdbcTemplate jdbc;

    ReviewAdminRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(adminJdbc);
    }

    private static @Nullable Instant instantOf(@Nullable Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toInstant();
    }

    @Override
    public Page<AdminReviewView> search(AdminReviewFilter filter, PageRequest pageRequest) {
        var conditions = new StringBuilder();
        var parameters = new MapSqlParameterSource()
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        if (filter.visibility() == ReviewVisibility.HIDDEN) {
            conditions.append(" and r.hidden_at is not null");
        } else if (filter.visibility() == ReviewVisibility.VISIBLE) {
            conditions.append(" and r.hidden_at is null");
        }
        if (filter.riderOnly()) {
            conditions.append(" and r.driver_rating is not null");
        }
        if (filter.rating() != null) {
            conditions.append(" and r.rating = :rating");
            parameters.addValue("rating", filter.rating());
        }
        if (filter.search() != null && !filter.search().isBlank()) {
            conditions.append("""
                 and (r.reviewer_name ilike :text escape '\\' or r.comment ilike :text escape '\\'
                      or b.display_name ilike :text escape '\\')
                """);
            parameters.addValue("text", "%" + escapeLike(filter.search().trim()) + "%");
        }
        if (filter.reportedOnly()) {
            conditions.append(" and exists (select 1 from reviews.review_report x where x.review_id = r.id and x.status = 'OPEN')");
        }
        if (filter.from() != null) {
            conditions.append(" and r.created_at >= :from");
            parameters.addValue("from", Timestamp.from(filter.from()));
        }
        if (filter.before() != null) {
            conditions.append(" and r.created_at < :before");
            parameters.addValue("before", Timestamp.from(filter.before()));
        }
        var items = jdbc.query("""
            select r.id, r.business_id, b.display_name as business_name, r.location_id, l.name as location_name,
                   r.customer_id, r.reviewer_name, r.rating, r.visit_id, r.food_rating,
                   r.service_rating, r.atmosphere_rating, r.comment, r.driver_rating, r.driver_comment, r.created_at,
                   r.hidden_at, r.hidden_reason, p.body, p.replied_at, p.updated_at,
                   (select count(*) from reviews.review_report x where x.review_id = r.id and x.status = 'OPEN') as open_reports
            """ + REVIEW_FROM + conditions + " order by r.created_at desc, r.id limit :limit offset :offset",
            parameters,
            (rs, rowNum) -> {
                var driverRating = rs.getInt("driver_rating");
                var hasDriver = !rs.wasNull();
                return new AdminReviewView(
                    (UUID) rs.getObject("id"), (UUID) rs.getObject("business_id"), rs.getString("business_name"),
                    (UUID) rs.getObject("location_id"), rs.getString("location_name"), (UUID) rs.getObject("customer_id"),
                    rs.getString("reviewer_name"), rs.getInt("rating"), ReviewRows.kindOf(rs),
                ReviewRows.marksOf(rs), rs.getString("comment"),
                    hasDriver ? driverRating : null, rs.getString("driver_comment"),
                    rs.getTimestamp("created_at").toInstant(), instantOf(rs.getTimestamp("hidden_at")),
                    rs.getString("hidden_reason"),
                    rs.getString("body") == null
                        ? null
                        : new VendorReply(
                            (UUID) rs.getObject("id"), rs.getString("body"), rs.getTimestamp("replied_at").toInstant(),
                            rs.getTimestamp("updated_at").toInstant()),
                    rs.getInt("open_reports"));
            });
        var total = jdbc.queryForObject("select count(*) " + REVIEW_FROM + conditions, parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Optional<ReviewRef> find(UUID reviewId) {
        return jdbc.query(
            "select id, business_id, customer_id, hidden_at from reviews.review where id = :id",
            new MapSqlParameterSource("id", reviewId),
            (rs, rowNum) -> new ReviewRef(
                (UUID) rs.getObject("id"), (UUID) rs.getObject("business_id"), (UUID) rs.getObject("customer_id"),
                rs.getTimestamp("hidden_at") != null)).stream().findFirst();
    }

    @Override
    public boolean hide(UUID reviewId, UUID adminId, String reason, Instant now) {
        return jdbc.update(
            "update reviews.review set hidden_at = :now, hidden_by = :admin, hidden_reason = :reason where id = :id and hidden_at is null",
            new MapSqlParameterSource().addValue("id", reviewId).addValue("admin", adminId)
                .addValue("reason", reason).addValue("now", Timestamp.from(now))) == 1;
    }

    @Override
    public boolean restore(UUID reviewId) {
        return jdbc.update(
            "update reviews.review set hidden_at = null, hidden_by = null, hidden_reason = null where id = :id and hidden_at is not null",
            new MapSqlParameterSource("id", reviewId)) == 1;
    }

    @Override
    public boolean insertReport(ReviewReport report) {
        return jdbc.update("""
            insert into reviews.review_report
                (id, review_id, business_id, reporter_type, reporter_id, reason, details, status, created_at)
            values (:id, :reviewId, :businessId, :type, :reporterId, :reason, :details, 'OPEN', :createdAt)
            on conflict (review_id, reporter_type, reporter_id) do nothing
            """,
            new MapSqlParameterSource()
                .addValue("id", report.id()).addValue("reviewId", report.reviewId())
                .addValue("businessId", report.businessId()).addValue("type", report.reporterType().name())
                .addValue("reporterId", report.reporterId()).addValue("reason", report.reason().name())
                .addValue("details", report.details()).addValue("createdAt", Timestamp.from(report.createdAt()))) == 1;
    }

    @Override
    public Page<ReviewReportView> reports(@Nullable ReportStatus status, PageRequest pageRequest) {
        var parameters = new MapSqlParameterSource()
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        var condition = "";
        if (status != null) {
            condition = " where x.status = :status";
            parameters.addValue("status", status.name());
        }
        var from = """
            from reviews.review_report x
            join reviews.review r on r.id = x.review_id
            join vendormanagement.business b on b.id = x.business_id
            """ + condition;
        var items = jdbc.query("""
            select x.*, b.display_name as business_name, r.reviewer_name, r.rating, r.comment, r.hidden_at
            """ + from + " order by (x.status = 'OPEN') desc, x.created_at desc, x.id limit :limit offset :offset",
            parameters,
            (rs, rowNum) -> new ReviewReportView(
                REPORT.mapRow(rs, rowNum), rs.getString("business_name"), rs.getString("reviewer_name"),
                rs.getInt("rating"), rs.getString("comment"), rs.getTimestamp("hidden_at") != null));
        var total = jdbc.queryForObject("select count(*) " + from, parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Optional<ReviewReport> findReport(UUID reportId) {
        return jdbc.query("select * from reviews.review_report where id = :id", new MapSqlParameterSource("id", reportId), REPORT)
            .stream().findFirst();
    }

    @Override
    public boolean resolveReport(UUID reportId, ReportStatus outcome, UUID adminId, @Nullable String note, Instant now) {
        return jdbc.update("""
            update reviews.review_report
            set status = :status, resolved_at = :now, resolved_by = :admin, resolution_note = :note
            where id = :id and status = 'OPEN'
            """,
            new MapSqlParameterSource().addValue("id", reportId).addValue("status", outcome.name())
                .addValue("admin", adminId).addValue("note", note).addValue("now", Timestamp.from(now))) == 1;
    }

    @Override
    public int resolveOpenReportsOf(UUID reviewId, UUID adminId, @Nullable String note, Instant now) {
        return jdbc.update("""
            update reviews.review_report
            set status = 'RESOLVED', resolved_at = :now, resolved_by = :admin, resolution_note = :note
            where review_id = :review and status = 'OPEN'
            """,
            new MapSqlParameterSource().addValue("review", reviewId).addValue("admin", adminId)
                .addValue("note", note).addValue("now", Timestamp.from(now)));
    }

    @Override
    public boolean hasReported(UUID reviewId, ReporterType type, UUID reporterId) {
        var count = jdbc.queryForObject(
            "select count(*) from reviews.review_report where review_id = :r and reporter_type = :t and reporter_id = :i",
            new MapSqlParameterSource().addValue("r", reviewId).addValue("t", type.name()).addValue("i", reporterId),
            Long.class);
        return count != null && count > 0;
    }

    private static String escapeLike(String text) {
        return text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }
}
