package com.amansi.vendormanagement.infrastructure;

import java.time.Instant;
import java.sql.Timestamp;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.DaySchedule;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Repository
class PublicLocationReaderImpl implements PublicLocationReader {

    private static final String PIN = "cast(st_setsrid(st_makepoint(:lng, :lat), 4326) as geography)";

    private static final String DISTANCE_FROM_PIN = "st_distance(l.geo_point, " + PIN + ")";

    private static final String NO_DISTANCE = "cast(null as double precision)";

    private static final String SELECT = """
        select l.id, l.business_id, l.name, l.address, l.city, l.province, l.latitude, l.longitude, l.status,
               l.booking_capacity_per_slot, b.display_name, b.business_phone_number, b.logo_url, b.cover_image_url, b.business_type,
               b.status as business_status, b.approved_at, %s as distance_meters
        from vendormanagement.location l
        join vendormanagement.business b on b.id = l.business_id
        """;

    private static final String COUNT = """
        select count(*)
        from vendormanagement.location l
        join vendormanagement.business b on b.id = l.business_id
        """;

    private static final String IN_CATEGORIES = """
        exists (
            select 1 from vendormanagement.business_category bc
            where bc.business_id = l.business_id and bc.category_id in (:categoryIds))
        """;

    private static final String WITHIN_RADIUS = "st_dwithin(l.geo_point, " + PIN + ", :radius)";

    private static final String CATEGORIES_OF = """
        select business_id, category_id
        from vendormanagement.business_category
        where business_id in (:businessIds)
        order by business_id, is_primary desc, category_id
        """;

    private static final String HOURS = """
        select location_id, day_of_week, opens_at, closes_at
        from vendormanagement.location_opening_hours
        where location_id in (:ids)
        """;

    private final NamedParameterJdbcTemplate jdbc;

    PublicLocationReaderImpl(JdbcTemplate jdbcTemplate) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbcTemplate);
    }

    @Override
    public Page<PublicLocationSnapshot> findPage(
            @Nullable GeoPoint pin, int radiusMeters, PageRequest pageRequest, @Nullable Set<UUID> categoryIds) {
        var params = parametersFor(pin)
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var conditions = new ArrayList<String>();
        if (pin != null) {
            params.addValue("radius", radiusMeters);
            conditions.add(WITHIN_RADIUS);
        }
        if (categoryIds != null) {
            params.addValue("categoryIds", categoryIds);
            conditions.add(IN_CATEGORIES);
        }
        var filter = conditions.isEmpty() ? "" : " where " + String.join(" and ", conditions);
        var order = pin == null ? "l.name, l.id" : "distance_meters, l.id";
        var rows = jdbc.query(selectFor(pin) + filter + " order by " + order + " limit :limit offset :offset", params,
            PublicLocationReaderImpl::mapRow);
        var total = jdbc.queryForObject(COUNT + filter, params, Long.class);
        return new Page<>(snapshotsOf(rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public List<PublicLocationSnapshot> findApprovedAfter(GeoPoint pin, int radiusMeters, Instant approvedAfter, int limit) {
        var params = parametersFor(pin).addValue("radius", radiusMeters).addValue("limit", limit)
            .addValue("approvedAfter", Timestamp.from(approvedAfter));
        return snapshotsOf(jdbc.query(
            selectFor(pin) + " where " + WITHIN_RADIUS + " and b.approved_at > :approvedAfter order by distance_meters, l.id limit :limit",
            params, PublicLocationReaderImpl::mapRow));
    }

    @Override
    public Map<UUID, List<UUID>> categoryIdsOf(Collection<UUID> businessIds) {
        if (businessIds.isEmpty()) {
            return Map.of();
        }
        var categories = new HashMap<UUID, List<UUID>>();
        jdbc.query(CATEGORIES_OF, Map.of("businessIds", businessIds), (RowCallbackHandler) rs ->
            categories.computeIfAbsent((UUID) rs.getObject("business_id"), id -> new ArrayList<>())
                .add((UUID) rs.getObject("category_id")));
        return categories;
    }

    @Override
    public List<PublicLocationSnapshot> findOfBusinesses(Collection<UUID> businessIds, @Nullable GeoPoint pin) {
        if (businessIds.isEmpty()) {
            return List.of();
        }
        var params = parametersFor(pin).addValue("businessIds", businessIds);
        var order = pin == null ? "l.name, l.id" : "distance_meters, l.id";
        var rows = jdbc.query(
            selectFor(pin) + " where l.business_id in (:businessIds) order by " + order, params,
            PublicLocationReaderImpl::mapRow);
        return snapshotsOf(rows);
    }

    @Override
    public Optional<PublicLocationSnapshot> findById(UUID locationId, @Nullable GeoPoint pin) {
        var params = parametersFor(pin).addValue("id", locationId);
        var rows = jdbc.query(selectFor(pin) + " where l.id = :id", params, PublicLocationReaderImpl::mapRow);
        return snapshotsOf(rows).stream().findFirst();
    }

    private static String selectFor(@Nullable GeoPoint pin) {
        return SELECT.formatted(pin == null ? NO_DISTANCE : DISTANCE_FROM_PIN);
    }

    private static MapSqlParameterSource parametersFor(@Nullable GeoPoint pin) {
        var params = new MapSqlParameterSource();
        if (pin != null) {
            params.addValue("lat", pin.latitude()).addValue("lng", pin.longitude());
        }
        return params;
    }

    private static LocationRow mapRow(ResultSet rs, int rowNum) throws SQLException {
        var rawDistance = rs.getDouble("distance_meters");
        Double distance = rs.wasNull() ? null : rawDistance;
        var approvedAt = rs.getTimestamp("approved_at");
        return new LocationRow(
            (UUID) rs.getObject("id"),
            (UUID) rs.getObject("business_id"),
            rs.getString("name"),
            rs.getString("address"),
            rs.getString("city"),
            rs.getString("province"),
            rs.getDouble("latitude"),
            rs.getDouble("longitude"),
            LocationStatus.valueOf(rs.getString("status")),
            rs.getInt("booking_capacity_per_slot"),
            rs.getString("display_name"),
            rs.getString("business_phone_number"),
            rs.getString("logo_url"),
            rs.getString("cover_image_url"),
            BusinessType.valueOf(rs.getString("business_type")),
            BusinessStatus.valueOf(rs.getString("business_status")),
            distance,
            approvedAt == null ? null : approvedAt.toInstant());
    }

    private List<PublicLocationSnapshot> snapshotsOf(List<LocationRow> rows) {
        var hours = hoursOf(rows.stream().map(LocationRow::id).toList());
        return rows.stream()
            .map(row -> new PublicLocationSnapshot(
                row.id(), row.businessId(), row.name(), row.address(), row.city(), row.province(), row.latitude(),
                row.longitude(), row.status(), row.bookingCapacityPerSlot(),
                hours.get(row.id()), row.businessDisplayName(), row.businessPhoneNumber(), row.businessLogoUrl(), row.businessCoverImageUrl(), row.businessType(), row.businessStatus(),
                row.distanceMeters(), row.approvedAt()))
            .toList();
    }

    private Map<UUID, OpeningHours> hoursOf(Collection<UUID> locationIds) {
        if (locationIds.isEmpty()) {
            return Map.of();
        }
        var schedules = new HashMap<UUID, List<DaySchedule>>();
        jdbc.query(HOURS, Map.of("ids", locationIds), (RowCallbackHandler) rs ->
            schedules.computeIfAbsent((UUID) rs.getObject("location_id"), id -> new ArrayList<>())
                .add(new DaySchedule(
                    DayOfWeek.valueOf(rs.getString("day_of_week")),
                    rs.getObject("opens_at", LocalTime.class),
                    rs.getObject("closes_at", LocalTime.class))));
        return schedules.entrySet().stream()
            .collect(Collectors.toMap(Map.Entry::getKey, entry -> new OpeningHours(entry.getValue())));
    }
}
