package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class JdbcDeliveryTaskRepository implements DeliveryTaskRepository {

    private static final String SELECT = "select " + DeliveryTaskRows.COLUMNS + " from deliverydispatch.delivery_task t ";

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcDeliveryTaskRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public boolean insertIfAbsent(DeliveryTask task) {
        var pickup = task.pickup();
        var dropoff = task.dropoff();
        return jdbc.update("""
            insert into deliverydispatch.delivery_task (
                id, order_id, business_id, customer_id, order_reference, status, driver_id, delivery_code,
                delivery_code_failures, offers_made, pickup_name, pickup_address, pickup_phone,
                pickup_latitude, pickup_longitude, dropoff_landmark, dropoff_street, dropoff_neighborhood,
                dropoff_city, dropoff_building_details, dropoff_note, dropoff_latitude, dropoff_longitude,
                recipient_name, recipient_phone, item_count, delivery_distance_meters,
                delivery_fee_minor_units, driver_earning_minor_units, currency, created_at, updated_at, version)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (order_id) do nothing
            """,
            task.id(), task.orderId(), task.businessId(), task.customerId(), task.orderReference(),
            task.status().name(), task.driverId(), task.deliveryCode(), task.deliveryCodeFailures(),
            task.offersMade(), pickup.name(), pickup.address(), pickup.phoneNumber(),
            pickup.point().latitude(), pickup.point().longitude(), dropoff.landmark(), dropoff.street(),
            dropoff.neighborhood(), dropoff.city(), dropoff.buildingDetails(), dropoff.note(),
            dropoff.point().latitude(), dropoff.point().longitude(), dropoff.recipientName(),
            dropoff.recipientPhone(), task.itemCount(), task.deliveryDistanceMeters(),
            task.deliveryFee().amountMinorUnits(), task.driverEarning().amountMinorUnits(),
            task.deliveryFee().currency().name(), Timestamp.from(task.createdAt()),
            Timestamp.from(task.updatedAt()), task.version()) == 1;
    }

    @Override
    public Optional<DeliveryTask> findById(UUID id) {
        return jdbc.query(SELECT + "where t.id = ?", DeliveryTaskRows.MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<DeliveryTask> findByIdForUpdate(UUID id) {
        return jdbc.query(SELECT + "where t.id = ? for update of t", DeliveryTaskRows.MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<DeliveryTask> findByOrderId(UUID orderId) {
        return jdbc.query(SELECT + "where t.order_id = ?", DeliveryTaskRows.MAPPER, orderId).stream().findFirst();
    }

    @Override
    public Optional<DeliveryTask> findInProgressByDriver(UUID driverId) {
        return named.query(
                SELECT + "where t.driver_id = :driver and t.status in (:statuses)",
                new MapSqlParameterSource("driver", driverId)
                    .addValue("statuses", names(DeliveryStatus.IN_PROGRESS)),
                DeliveryTaskRows.MAPPER)
            .stream().findFirst();
    }

    @Override
    public List<UUID> findUnassignedIds() {
        return jdbc.queryForList(
            "select id from deliverydispatch.delivery_task where status = 'UNASSIGNED' order by created_at", UUID.class);
    }

    @Override
    public Page<DeliveryTask> findByStatuses(Set<DeliveryStatus> statuses, PageRequest pageRequest) {
        var parameters = new MapSqlParameterSource("statuses", names(statuses))
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var total = named.queryForObject(
            "select count(*) from deliverydispatch.delivery_task where status in (:statuses)", parameters, Long.class);
        var items = named.query(
            SELECT + "where t.status in (:statuses) order by t.created_at limit :limit offset :offset",
            parameters, DeliveryTaskRows.MAPPER);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Page<DeliveryTask> findByBusiness(UUID businessId, PageRequest pageRequest) {
        var parameters = new MapSqlParameterSource("business", businessId)
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var total = named.queryForObject(
            "select count(*) from deliverydispatch.delivery_task where business_id = :business", parameters, Long.class);
        var items = named.query(
            SELECT + "where t.business_id = :business order by t.created_at desc limit :limit offset :offset",
            parameters, DeliveryTaskRows.MAPPER);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public boolean save(DeliveryTask task) {
        var timestamps = new StringBuilder();
        var parameters = new MapSqlParameterSource()
            .addValue("id", task.id())
            .addValue("version", task.version())
            .addValue("status", task.status().name())
            .addValue("driver", task.driverId())
            .addValue("failures", task.deliveryCodeFailures())
            .addValue("offers", task.offersMade())
            .addValue("landmark", task.dropoff().landmark())
            .addValue("street", task.dropoff().street())
            .addValue("neighborhood", task.dropoff().neighborhood())
            .addValue("city", task.dropoff().city())
            .addValue("building", task.dropoff().buildingDetails())
            .addValue("note", task.dropoff().note())
            .addValue("recipientName", task.dropoff().recipientName())
            .addValue("recipientPhone", task.dropoff().recipientPhone())
            .addValue("updatedAt", Timestamp.from(task.updatedAt()));
        for (var status : DeliveryTaskRows.TIMED_STATUSES) {
            var column = DeliveryTaskRows.column(status);
            var reached = task.reachedAt(status);
            timestamps.append(", ").append(column).append(" = :").append(column);
            parameters.addValue(column, reached == null ? null : Timestamp.from(reached));
        }
        var saved = named.update("""
            update deliverydispatch.delivery_task
            set status = :status, driver_id = :driver, delivery_code_failures = :failures, offers_made = :offers,
                dropoff_landmark = :landmark, dropoff_street = :street, dropoff_neighborhood = :neighborhood,
                dropoff_city = :city, dropoff_building_details = :building, dropoff_note = :note,
                recipient_name = :recipientName, recipient_phone = :recipientPhone,
                updated_at = :updatedAt, version = version + 1
            """ + timestamps + " where id = :id and version = :version", parameters) == 1;
        if (saved) {
            task.markPersisted();
        }
        return saved;
    }

    private static List<String> names(Set<DeliveryStatus> statuses) {
        return statuses.stream().map(DeliveryStatus::name).toList();
    }
}
