package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import com.amansi.deliverydispatch.domain.DeliveryAssignmentRepository;
import com.amansi.deliverydispatch.domain.DeliveredTotals;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DriverHistoryEntry;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Repository
class JdbcDeliveryAssignmentRepository implements DeliveryAssignmentRepository {

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcDeliveryAssignmentRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public void open(UUID deliveryTaskId, UUID driverId, Instant now) {
        jdbc.update("""
            insert into deliverydispatch.delivery_assignment (id, delivery_task_id, driver_id, outcome, assigned_at)
            values (?, ?, ?, 'IN_PROGRESS', ?)
            """, UUID.randomUUID(), deliveryTaskId, driverId, Timestamp.from(now));
    }

    @Override
    public void close(UUID deliveryTaskId, AssignmentOutcome outcome, @Nullable String releaseReason, Instant now) {
        jdbc.update("""
            update deliverydispatch.delivery_assignment set outcome = ?, release_reason = ?, ended_at = ?
            where delivery_task_id = ? and outcome = 'IN_PROGRESS'
            """, outcome.name(), releaseReason, Timestamp.from(now), deliveryTaskId);
    }

    @Override
    public int removeFromHistory(UUID deliveryTaskId, UUID driverId, Instant now) {
        return jdbc.update("""
            update deliverydispatch.delivery_assignment
            set removed_by_driver_at = coalesce(removed_by_driver_at, ?)
            where delivery_task_id = ? and driver_id = ? and outcome <> 'IN_PROGRESS'
            """, Timestamp.from(now), deliveryTaskId, driverId);
    }

    @Override
    public boolean hasOpenAssignment(UUID deliveryTaskId, UUID driverId) {
        return Boolean.TRUE.equals(jdbc.queryForObject("""
            select exists (
                select 1 from deliverydispatch.delivery_assignment
                where delivery_task_id = ? and driver_id = ? and outcome = 'IN_PROGRESS')
            """, Boolean.class, deliveryTaskId, driverId));
    }

    @Override
    public DeliveredTotals deliveredBetween(UUID driverId, Instant from, Instant to) {
        return jdbc.queryForObject("""
            select count(*) as deliveries, coalesce(sum(t.driver_earning_minor_units), 0) as earning
            from deliverydispatch.delivery_assignment a
            join deliverydispatch.delivery_task t on t.id = a.delivery_task_id
            where a.driver_id = ? and a.outcome = 'DELIVERED' and a.ended_at >= ? and a.ended_at < ?
            """,
            (rs, rowNum) -> new DeliveredTotals(rs.getInt("deliveries"), rs.getLong("earning")),
            driverId, Timestamp.from(from), Timestamp.from(to));
    }

    @Override
    public Page<DriverHistoryEntry> historyOf(UUID driverId, Set<AssignmentOutcome> outcomes, PageRequest pageRequest) {
        var parameters = new MapSqlParameterSource("driver", driverId)
            .addValue("outcomes", outcomes.stream().map(AssignmentOutcome::name).toList())
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var total = named.queryForObject("""
            select count(*) from deliverydispatch.delivery_assignment
            where driver_id = :driver and outcome in (:outcomes) and removed_by_driver_at is null
            """, parameters, Long.class);
        var rows = named.query("""
            select delivery_task_id, outcome, release_reason, assigned_at, ended_at
            from deliverydispatch.delivery_assignment
            where driver_id = :driver and outcome in (:outcomes) and removed_by_driver_at is null
            order by assigned_at desc limit :limit offset :offset
            """, parameters, (rs, rowNum) -> new AssignmentRow(
                rs.getObject("delivery_task_id", UUID.class), AssignmentOutcome.valueOf(rs.getString("outcome")),
                rs.getString("release_reason"), rs.getTimestamp("assigned_at").toInstant(),
                rs.getTimestamp("ended_at") == null ? null : rs.getTimestamp("ended_at").toInstant()));
        var tasks = tasksById(rows.stream().map(AssignmentRow::deliveryTaskId).distinct().toList());
        var entries = rows.stream()
            .map(row -> new DriverHistoryEntry(
                tasks.stream().filter(task -> task.id().equals(row.deliveryTaskId())).findFirst().orElseThrow(),
                row.outcome(), row.releaseReason(), row.assignedAt(), row.endedAt()))
            .toList();
        return new Page<>(entries, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private List<DeliveryTask> tasksById(List<UUID> ids) {
        if (ids.isEmpty()) {
            return List.of();
        }
        return named.query(
            "select " + DeliveryTaskRows.COLUMNS + " from deliverydispatch.delivery_task t where t.id in (:ids)",
            new MapSqlParameterSource("ids", ids), DeliveryTaskRows.MAPPER);
    }
}
