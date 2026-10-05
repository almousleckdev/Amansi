package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DropoffPoint;
import com.amansi.deliverydispatch.domain.PickupPoint;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.RowMapper;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.Arrays;
import java.util.EnumMap;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

final class DeliveryTaskRows {

    static final List<DeliveryStatus> TIMED_STATUSES = Arrays.stream(DeliveryStatus.values())
        .filter(status -> status != DeliveryStatus.UNASSIGNED)
        .toList();

    static final String COLUMNS = """
        t.id, t.order_id, t.business_id, t.customer_id, t.order_reference, t.status, t.driver_id, t.delivery_code,
        t.delivery_code_failures, t.offers_made, t.pickup_name, t.pickup_address, t.pickup_phone,
        t.pickup_latitude, t.pickup_longitude, t.dropoff_landmark, t.dropoff_street, t.dropoff_neighborhood,
        t.dropoff_city, t.dropoff_building_details, t.dropoff_note, t.dropoff_latitude, t.dropoff_longitude,
        t.recipient_name, t.recipient_phone, t.item_count, t.delivery_distance_meters,
        t.delivery_fee_minor_units, t.driver_earning_minor_units, t.currency, t.created_at, t.updated_at, t.version,
        """ + String.join(", ", TIMED_STATUSES.stream().map(status -> "t." + column(status)).toList());

    static final RowMapper<DeliveryTask> MAPPER = DeliveryTaskRows::map;

    private DeliveryTaskRows() {
    }

    static String column(DeliveryStatus status) {
        return status.name().toLowerCase(Locale.ROOT) + "_at";
    }

    private static DeliveryTask map(ResultSet rs, int rowNum) throws SQLException {
        var currency = CurrencyCode.valueOf(rs.getString("currency"));
        var reachedAt = new EnumMap<DeliveryStatus, Instant>(DeliveryStatus.class);
        for (var status : TIMED_STATUSES) {
            var timestamp = rs.getTimestamp(column(status));
            if (timestamp != null) {
                reachedAt.put(status, timestamp.toInstant());
            }
        }
        return DeliveryTask.reconstitute(
            rs.getObject("id", UUID.class), rs.getObject("order_id", UUID.class),
            rs.getObject("business_id", UUID.class), rs.getObject("customer_id", UUID.class),
            rs.getString("order_reference"), DeliveryStatus.valueOf(rs.getString("status")),
            rs.getObject("driver_id", UUID.class), rs.getString("delivery_code"),
            rs.getInt("delivery_code_failures"), rs.getInt("offers_made"),
            new PickupPoint(
                rs.getString("pickup_name"), rs.getString("pickup_address"), nullable(rs, "pickup_phone"),
                GeoPoint.of(rs.getDouble("pickup_latitude"), rs.getDouble("pickup_longitude"))),
            new DropoffPoint(
                GeoPoint.of(rs.getDouble("dropoff_latitude"), rs.getDouble("dropoff_longitude")),
                rs.getString("dropoff_landmark"), nullable(rs, "dropoff_street"),
                nullable(rs, "dropoff_neighborhood"), nullable(rs, "dropoff_city"),
                nullable(rs, "dropoff_building_details"), nullable(rs, "dropoff_note"),
                nullable(rs, "recipient_name"), nullable(rs, "recipient_phone")),
            rs.getInt("item_count"), rs.getLong("delivery_distance_meters"),
            Money.of(rs.getLong("delivery_fee_minor_units"), currency),
            Money.of(rs.getLong("driver_earning_minor_units"), currency),
            rs.getTimestamp("created_at").toInstant(), reachedAt,
            rs.getTimestamp("updated_at").toInstant(), rs.getLong("version"));
    }

    private static @Nullable String nullable(ResultSet rs, String column) throws SQLException {
        return rs.getString(column);
    }
}
