package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.FeedbackAuthorType;
import com.amansi.reviews.domain.FeedbackKind;
import com.amansi.reviews.domain.FeedbackStatus;
import com.amansi.reviews.domain.FeedbackTopic;
import com.amansi.reviews.domain.PlatformFeedback;
import com.amansi.reviews.domain.PlatformFeedbackFilter;
import com.amansi.reviews.domain.PlatformFeedbackRepository;
import com.amansi.reviews.domain.PlatformFeedbackView;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Repository
class PlatformFeedbackRepositoryImpl implements PlatformFeedbackRepository {

    private static final String FROM = """
        from reviews.platform_feedback f
        left join vendormanagement.business b on b.id = f.business_id
        where f.kind in (:kinds)
        """;

    private final NamedParameterJdbcTemplate appJdbc;
    private final NamedParameterJdbcTemplate adminJdbc;

    PlatformFeedbackRepositoryImpl(JdbcTemplate appJdbc, @Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.appJdbc = new NamedParameterJdbcTemplate(appJdbc);
        this.adminJdbc = new NamedParameterJdbcTemplate(adminJdbc);
    }

    private static @Nullable Instant instantOf(@Nullable Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toInstant();
    }

    @Override
    public void insert(PlatformFeedback feedback) {
        appJdbc.update("""
            insert into reviews.platform_feedback
                (id, author_type, author_id, business_id, author_label, kind, topic, rating, message, status, created_at)
            values (:id, :authorType, :authorId, :businessId, :authorLabel, :kind, :topic, :rating, :message, :status, :createdAt)
            """,
            new MapSqlParameterSource()
                .addValue("id", feedback.id()).addValue("authorType", feedback.authorType().name())
                .addValue("authorId", feedback.authorId()).addValue("businessId", feedback.businessId()).addValue("authorLabel", feedback.authorLabel())
                .addValue("kind", feedback.kind().name()).addValue("topic", feedback.topic().name())
                .addValue("rating", feedback.rating()).addValue("message", feedback.message())
                .addValue("status", feedback.status().name()).addValue("createdAt", Timestamp.from(feedback.createdAt())));
    }

    @Override
    public Page<PlatformFeedbackView> search(PlatformFeedbackFilter filter, PageRequest pageRequest) {
        var conditions = new StringBuilder();
        var parameters = new MapSqlParameterSource()
            .addValue("kinds", filter.kinds().stream().map(Enum::name).toList())
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        if (filter.authorType() != null) {
            conditions.append(" and f.author_type = :authorType");
            parameters.addValue("authorType", filter.authorType().name());
        }
        if (filter.status() != null) {
            conditions.append(" and f.status = :status");
            parameters.addValue("status", filter.status().name());
        }
        if (filter.topic() != null) {
            conditions.append(" and f.topic = :topic");
            parameters.addValue("topic", filter.topic().name());
        }
        if (filter.rating() != null) {
            conditions.append(" and f.rating = :rating");
            parameters.addValue("rating", filter.rating());
        }
        if (filter.search() != null && !filter.search().isBlank()) {
            conditions.append("""
                 and (f.message ilike :text escape '\\' or b.display_name ilike :text escape '\\'
                      or f.author_label ilike :text escape '\\')
                """);
            parameters.addValue("text", "%" + escapeLike(filter.search().trim()) + "%");
        }
        if (filter.from() != null) {
            conditions.append(" and f.created_at >= :from");
            parameters.addValue("from", Timestamp.from(filter.from()));
        }
        if (filter.before() != null) {
            conditions.append(" and f.created_at < :before");
            parameters.addValue("before", Timestamp.from(filter.before()));
        }
        var items = adminJdbc.query("""
            select f.id, f.author_type, f.kind, f.topic, f.rating, f.message, f.status, f.created_at, f.resolved_at,
                   f.resolution_note, coalesce(b.display_name, f.author_label, 'Deleted account') as author_label
            """ + FROM + conditions + """
             order by (f.status = 'OPEN') desc, f.created_at desc, f.id limit :limit offset :offset
            """,
            parameters,
            (rs, rowNum) -> {
                var rating = rs.getInt("rating");
                var hasRating = !rs.wasNull();
                return new PlatformFeedbackView(
                    (UUID) rs.getObject("id"), FeedbackAuthorType.valueOf(rs.getString("author_type")),
                    rs.getString("author_label"), FeedbackKind.valueOf(rs.getString("kind")),
                    FeedbackTopic.valueOf(rs.getString("topic")), hasRating ? rating : null, rs.getString("message"),
                    FeedbackStatus.valueOf(rs.getString("status")), rs.getTimestamp("created_at").toInstant(),
                    instantOf(rs.getTimestamp("resolved_at")), rs.getString("resolution_note"));
            });
        var total = adminJdbc.queryForObject("select count(*) " + FROM + conditions, parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public boolean close(UUID id, FeedbackStatus outcome, UUID adminId, @Nullable String note, Instant now) {
        return adminJdbc.update("""
            update reviews.platform_feedback
            set status = :status, resolved_at = :now, resolved_by = :admin, resolution_note = :note
            where id = :id and status = 'OPEN' and kind <> 'REVIEW'
            """,
            new MapSqlParameterSource().addValue("id", id).addValue("status", outcome.name())
                .addValue("admin", adminId).addValue("note", note).addValue("now", Timestamp.from(now))) == 1;
    }

    private static String escapeLike(String text) {
        return text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }
}
