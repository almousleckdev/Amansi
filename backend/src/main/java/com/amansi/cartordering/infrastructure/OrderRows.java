package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.CancelReason;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDiscount;
import com.amansi.cartordering.domain.OrderDiscountSource;
import com.amansi.cartordering.domain.OrderDiscountTarget;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.cartordering.domain.OrderQuote;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

final class OrderRows {

    static final String COLUMNS = """
        id, customer_id, business_id, location_id, business_display_name, location_name, business_logo_url, reference,
        status,
        delivery_latitude, delivery_longitude, delivery_landmark, delivery_label, delivery_note,
        delivery_recipient_name, delivery_recipient_phone, delivery_street, delivery_neighborhood, delivery_city,
        delivery_building_details, distance_meters,
        subtotal_minor_units, delivery_fee_minor_units, commission_minor_units, driver_fee_minor_units,
        total_minor_units, currency, placed_at, paid_at, accepted_at, preparing_at, ready_at, delivered_at,
        rejected_at, cancelled_at, cancel_reason, status_reason, preparation_minutes, expedite_requested_at, updated_at,
        discount_minor_units, platform_funded_discount_minor_units, vendor_funded_discount_minor_units
        """;

    private OrderRows() {
    }

    static @Nullable Timestamp timestampOf(@Nullable Instant instant) {
        return instant == null ? null : Timestamp.from(instant);
    }

    static @Nullable String cancelReasonName(@Nullable CancelReason reason) {
        return reason == null ? null : reason.name();
    }

    private static @Nullable Instant instantOf(@Nullable Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toInstant();
    }

    static OrderRow map(ResultSet rs, int rowNum) throws SQLException {
        var currency = CurrencyCode.valueOf(rs.getString("currency"));
        var quote = new OrderQuote(
            Money.of(rs.getLong("subtotal_minor_units"), currency),
            Money.of(rs.getLong("delivery_fee_minor_units"), currency),
            Money.of(rs.getLong("commission_minor_units"), currency),
            Money.of(rs.getLong("driver_fee_minor_units"), currency),
            Money.of(rs.getLong("discount_minor_units"), currency),
            Money.of(rs.getLong("total_minor_units"), currency),
            rs.getLong("distance_meters"));
        var delivery = new DeliveryAddress(
            GeoPoint.of(rs.getDouble("delivery_latitude"), rs.getDouble("delivery_longitude")),
            rs.getString("delivery_landmark"), rs.getString("delivery_label"), rs.getString("delivery_note"),
            rs.getString("delivery_recipient_name"), rs.getString("delivery_recipient_phone"),
            rs.getString("delivery_street"), rs.getString("delivery_neighborhood"), rs.getString("delivery_city"),
            rs.getString("delivery_building_details"));
        var paid = rs.getTimestamp("paid_at");
        var cancelled = rs.getTimestamp("cancelled_at");
        var cancelReason = rs.getString("cancel_reason");
        var preparationMinutes = rs.getObject("preparation_minutes", Integer.class);
        return new OrderRow(
            (UUID) rs.getObject("id"), (UUID) rs.getObject("customer_id"), (UUID) rs.getObject("business_id"),
            (UUID) rs.getObject("location_id"), rs.getString("business_display_name"), rs.getString("location_name"),
            rs.getString("business_logo_url"), rs.getString("reference"), OrderStatus.valueOf(rs.getString("status")), delivery, quote, currency,
            rs.getTimestamp("placed_at").toInstant(), instantOf(paid), instantOf(rs.getTimestamp("accepted_at")),
            instantOf(rs.getTimestamp("preparing_at")), instantOf(rs.getTimestamp("ready_at")),
            instantOf(rs.getTimestamp("delivered_at")),
            instantOf(rs.getTimestamp("rejected_at")), instantOf(cancelled),
            cancelReason == null ? null : CancelReason.valueOf(cancelReason), rs.getString("status_reason"),
            preparationMinutes, instantOf(rs.getTimestamp("expedite_requested_at")), rs.getTimestamp("updated_at").toInstant());
    }

    static List<Order> hydrate(NamedParameterJdbcTemplate named, List<OrderRow> rows) {
        if (rows.isEmpty()) {
            return List.of();
        }
        var ids = rows.stream().map(OrderRow::id).toList();
        var currencies = new HashMap<UUID, CurrencyCode>();
        rows.forEach(row -> currencies.put(row.id(), row.currency()));
        var optionsByLine = new HashMap<UUID, List<OrderLineOption>>();
        var lineCurrency = new HashMap<UUID, CurrencyCode>();
        var linesByOrder = new HashMap<UUID, List<OrderLine>>();
        named.query("""
            select id, order_id from cartordering.order_line where order_id in (:ids)
            """,
            new MapSqlParameterSource("ids", ids),
            (RowCallbackHandler) rs -> lineCurrency.put(
                (UUID) rs.getObject("id"), currencies.get((UUID) rs.getObject("order_id"))));
        named.query("""
            select o.order_line_id, o.option_id, o.option_name, o.price_delta_minor_units
            from cartordering.order_line_option o
            join cartordering.order_line l on l.id = o.order_line_id
            where l.order_id in (:ids)
            order by o.option_name, o.id
            """,
            new MapSqlParameterSource("ids", ids),
            (RowCallbackHandler) rs -> {
                var lineId = (UUID) rs.getObject("order_line_id");
                optionsByLine.computeIfAbsent(lineId, key -> new ArrayList<>()).add(new OrderLineOption(
                    (UUID) rs.getObject("option_id"), rs.getString("option_name"),
                    Money.of(rs.getLong("price_delta_minor_units"), lineCurrency.get(lineId))));
            });
        named.query("""
            select id, order_id, product_id, product_name, unit_price_minor_units, quantity, line_total_minor_units,
                   image_url, discount_minor_units, promotion_id
            from cartordering.order_line
            where order_id in (:ids)
            order by position, id
            """,
            new MapSqlParameterSource("ids", ids),
            (RowCallbackHandler) rs -> {
                var lineId = (UUID) rs.getObject("id");
                var orderId = (UUID) rs.getObject("order_id");
                var currency = currencies.get(orderId);
                linesByOrder.computeIfAbsent(orderId, key -> new ArrayList<>()).add(new OrderLine(
                    lineId, (UUID) rs.getObject("product_id"), rs.getString("product_name"),
                    Money.of(rs.getLong("unit_price_minor_units"), currency), rs.getInt("quantity"),
                    Money.of(rs.getLong("line_total_minor_units"), currency),
                    optionsByLine.getOrDefault(lineId, List.of()), rs.getString("image_url"),
                    Money.of(rs.getLong("discount_minor_units"), currency), (UUID) rs.getObject("promotion_id")));
            });
        var discountsByOrder = new HashMap<UUID, List<OrderDiscount>>();
        named.query("""
            select order_id, source_type, source_id, source_label, target, amount_minor_units,
                   platform_funded_minor_units, vendor_funded_minor_units
            from cartordering.order_discount
            where order_id in (:ids)
            order by target, source_type, id
            """,
            new MapSqlParameterSource("ids", ids),
            (RowCallbackHandler) rs -> {
                var orderId = (UUID) rs.getObject("order_id");
                var currency = currencies.get(orderId);
                discountsByOrder.computeIfAbsent(orderId, key -> new ArrayList<>()).add(new OrderDiscount(
                    OrderDiscountSource.valueOf(rs.getString("source_type")), (UUID) rs.getObject("source_id"),
                    rs.getString("source_label"), OrderDiscountTarget.valueOf(rs.getString("target")),
                    Money.of(rs.getLong("amount_minor_units"), currency),
                    Money.of(rs.getLong("platform_funded_minor_units"), currency),
                    Money.of(rs.getLong("vendor_funded_minor_units"), currency)));
            });
        Map<UUID, List<OrderLine>> lines = linesByOrder;
        return rows.stream()
            .map(row -> Order.reconstitute(
                row.id(), row.customerId(), row.businessId(), row.locationId(), row.businessDisplayName(),
                row.locationName(), row.businessLogoUrl(), row.reference(), row.status(), row.delivery(), row.quote(),
                lines.getOrDefault(row.id(), List.of()), row.placedAt(), row.paidAt(), row.acceptedAt(), row.preparingAt(),
                row.readyAt(), row.deliveredAt(), row.rejectedAt(), row.cancelledAt(), row.cancelReason(),
                row.statusReason(), row.preparationMinutes(), row.expediteRequestedAt(), row.updatedAt(),
                discountsByOrder.getOrDefault(row.id(), List.of())))
            .toList();
    }
}
