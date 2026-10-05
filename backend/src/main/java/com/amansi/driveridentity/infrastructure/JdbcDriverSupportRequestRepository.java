package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverSupportRequest;
import com.amansi.driveridentity.domain.DriverSupportRequestRepository;
import com.amansi.driveridentity.domain.SupportCategory;
import com.amansi.driveridentity.domain.SupportRequestStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class JdbcDriverSupportRequestRepository implements DriverSupportRequestRepository {

    private static final String SELECT = """
        select id, driver_id, category, delivery_task_id, message, status, created_at, resolved_at, resolved_by
        from driveridentity.driver_support_request
        """;

    private static final RowMapper<DriverSupportRequest> MAPPER = (rs, rowNum) -> {
        var resolvedAt = rs.getTimestamp("resolved_at");
        return DriverSupportRequest.reconstitute(
            rs.getObject("id", UUID.class), rs.getObject("driver_id", UUID.class),
            SupportCategory.valueOf(rs.getString("category")), rs.getObject("delivery_task_id", UUID.class),
            rs.getString("message"), SupportRequestStatus.valueOf(rs.getString("status")),
            rs.getTimestamp("created_at").toInstant(), resolvedAt == null ? null : resolvedAt.toInstant(),
            rs.getObject("resolved_by", UUID.class));
    };

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcDriverSupportRequestRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public void insert(DriverSupportRequest request) {
        jdbc.update("""
            insert into driveridentity.driver_support_request
                (id, driver_id, category, delivery_task_id, message, status, created_at)
            values (?, ?, ?, ?, ?, ?, ?)
            """,
            request.id(), request.driverId(), request.category().name(), request.deliveryTaskId(), request.message(),
            request.status().name(), Timestamp.from(request.createdAt()));
    }

    @Override
    public Optional<DriverSupportRequest> findByIdForUpdate(UUID id) {
        return jdbc.query(SELECT + "where id = ? for update", MAPPER, id).stream().findFirst();
    }

    @Override
    public void save(DriverSupportRequest request) {
        jdbc.update(
            "update driveridentity.driver_support_request set status = ?, resolved_at = ?, resolved_by = ? where id = ?",
            request.status().name(),
            request.resolvedAt() == null ? null : Timestamp.from(request.resolvedAt()), request.resolvedBy(),
            request.id());
    }

    @Override
    public Page<DriverSupportRequest> findByDriver(UUID driverId, PageRequest pageRequest) {
        var total = jdbc.queryForObject(
            "select count(*) from driveridentity.driver_support_request where driver_id = ?", Long.class, driverId);
        var items = jdbc.query(
            SELECT + "where driver_id = ? order by created_at desc limit ? offset ?",
            MAPPER, driverId, pageRequest.size(), pageRequest.offset());
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Page<DriverSupportRequest> findByStatuses(Set<SupportRequestStatus> statuses, PageRequest pageRequest) {
        var parameters = new MapSqlParameterSource("statuses", statuses.stream().map(SupportRequestStatus::name).toList())
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var total = named.queryForObject(
            "select count(*) from driveridentity.driver_support_request where status in (:statuses)",
            parameters, Long.class);
        var items = named.query(
            SELECT + "where status in (:statuses) order by created_at limit :limit offset :offset", parameters, MAPPER);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }
}
