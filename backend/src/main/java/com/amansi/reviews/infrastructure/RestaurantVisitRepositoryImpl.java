package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.RestaurantVisit;
import com.amansi.reviews.domain.RestaurantVisitRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class RestaurantVisitRepositoryImpl implements RestaurantVisitRepository {

    private static final int BATCH = 200;
    private static final String COLUMNS = """
        id, customer_id, business_id, location_id, business_name, table_visit_id, booking_id, started_at, ended_at,
        left_unpaid
        """;
    private static final String SELECT = "select " + COLUMNS + " from reviews.restaurant_visit v ";
    private static final String REVIEWABLE = """
        not v.left_unpaid and v.ended_at > :oldest
        and not exists (select 1 from reviews.review r where r.visit_id = v.id)
        """;

    private final NamedParameterJdbcTemplate jdbc;

    RestaurantVisitRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public void lockStaysOf(UUID customerId, UUID locationId) {
        jdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended(:key, 0))::text",
            new MapSqlParameterSource("key", "stay@" + customerId + "@" + locationId), String.class);
    }

    @Override
    public Optional<RestaurantVisit> find(UUID visitId, UUID customerId) {
        return first("where id = :id and customer_id = :customerId",
            new MapSqlParameterSource("id", visitId).addValue("customerId", customerId));
    }

    @Override
    public Optional<RestaurantVisit> findByTableVisit(UUID tableVisitId, UUID customerId) {
        return first("where table_visit_id = :id and customer_id = :customerId",
            new MapSqlParameterSource("id", tableVisitId).addValue("customerId", customerId));
    }

    @Override
    public Optional<RestaurantVisit> findByBooking(UUID bookingId) {
        return first("where booking_id = :id", new MapSqlParameterSource("id", bookingId));
    }

    @Override
    public Optional<RestaurantVisit> findBookedStayDuring(
            UUID customerId, UUID locationId, Instant from, Instant until) {
        return firstDuring("table_visit_id is null", customerId, locationId, from, until);
    }

    @Override
    public Optional<RestaurantVisit> findTableStayDuring(
            UUID customerId, UUID locationId, Instant from, Instant until) {
        return firstDuring("booking_id is null", customerId, locationId, from, until);
    }

    @Override
    public void save(RestaurantVisit visit) {
        jdbc.update("""
            insert into reviews.restaurant_visit
                (id, customer_id, business_id, location_id, business_name, table_visit_id, booking_id, started_at,
                 ended_at, left_unpaid)
            values (:id, :customerId, :businessId, :locationId, :businessName, :tableVisitId, :bookingId, :startedAt,
                    :endedAt, :leftUnpaid)
            on conflict (id) do update
                set table_visit_id = excluded.table_visit_id, booking_id = excluded.booking_id,
                    started_at = excluded.started_at, ended_at = excluded.ended_at, left_unpaid = excluded.left_unpaid
            """,
            new MapSqlParameterSource("id", visit.id()).addValue("customerId", visit.customerId())
                .addValue("businessId", visit.businessId()).addValue("locationId", visit.locationId())
                .addValue("businessName", visit.businessName()).addValue("tableVisitId", visit.tableVisitId())
                .addValue("bookingId", visit.bookingId()).addValue("startedAt", Timestamp.from(visit.startedAt()))
                .addValue("endedAt", Timestamp.from(visit.endedAt())).addValue("leftUnpaid", visit.leftUnpaid()));
    }

    @Override
    public void deleteUnreviewed(UUID visitId) {
        jdbc.update("""
            delete from reviews.restaurant_visit v
            where v.id = :id and not exists (select 1 from reviews.review r where r.visit_id = v.id)
            """,
            new MapSqlParameterSource("id", visitId));
    }

    @Override
    public List<RestaurantVisit> toReview(UUID customerId, Instant now) {
        return jdbc.query(
            SELECT + "where v.customer_id = :customerId and v.ended_at <= :now and " + REVIEWABLE
                + " order by v.ended_at desc, v.id limit " + BATCH,
            reviewableAt(now).addValue("customerId", customerId), RestaurantVisitRepositoryImpl::visitOf);
    }

    @Override
    public List<RestaurantVisit> claimRequests(Instant endedBefore, Instant now) {
        return claim("asked_at", "v.asked_at is null and v.ended_at <= :before", "v.ended_at", endedBefore, now);
    }

    @Override
    public List<RestaurantVisit> claimReminders(Instant askedBefore, Instant now) {
        return claim(
            "reminded_at", "v.reminded_at is null and v.asked_at <= :before", "v.asked_at", askedBefore, now);
    }

    private List<RestaurantVisit> claim(String mark, String due, String order, Instant before, Instant now) {
        return jdbc.query(
            "update reviews.restaurant_visit set " + mark + " = :now where id in (select v.id from reviews.restaurant_visit v where "
                + due + " and " + REVIEWABLE + " order by " + order + " limit " + BATCH
                + " for update skip locked) returning " + COLUMNS,
            reviewableAt(now).addValue("before", Timestamp.from(before)), RestaurantVisitRepositoryImpl::visitOf);
    }

    private static MapSqlParameterSource reviewableAt(Instant now) {
        return new MapSqlParameterSource("now", Timestamp.from(now))
            .addValue("oldest", Timestamp.from(now.minus(RestaurantVisit.REVIEWABLE_FOR)));
    }

    private Optional<RestaurantVisit> firstDuring(
            String missing, UUID customerId, UUID locationId, Instant from, Instant until) {
        return first(
            "where customer_id = :customerId and location_id = :locationId and started_at <= :until and ended_at >= :from and "
                + missing + " order by started_at limit 1",
            new MapSqlParameterSource("customerId", customerId).addValue("locationId", locationId)
                .addValue("from", Timestamp.from(from)).addValue("until", Timestamp.from(until)));
    }

    private Optional<RestaurantVisit> first(String condition, MapSqlParameterSource parameters) {
        return jdbc.query(SELECT + condition, parameters, RestaurantVisitRepositoryImpl::visitOf).stream().findFirst();
    }

    private static RestaurantVisit visitOf(ResultSet rs, int row) throws SQLException {
        return new RestaurantVisit(
            rs.getObject("id", UUID.class), rs.getObject("customer_id", UUID.class),
            rs.getObject("business_id", UUID.class), rs.getObject("location_id", UUID.class),
            rs.getString("business_name"), rs.getObject("table_visit_id", UUID.class),
            rs.getObject("booking_id", UUID.class), rs.getTimestamp("started_at").toInstant(),
            rs.getTimestamp("ended_at").toInstant(), rs.getBoolean("left_unpaid"));
    }
}
