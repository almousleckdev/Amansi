package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.CancelReason;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.cartordering.domain.OrderQuote;
import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
class OrderRepositoryImpl implements OrderRepository {

    private static final String ORDER_COLUMNS = """
        id, customer_id, business_id, location_id, business_display_name, location_name, reference, status,
        delivery_latitude, delivery_longitude, delivery_landmark, delivery_label, delivery_note, distance_meters,
        subtotal_minor_units, delivery_fee_minor_units, commission_minor_units, commission_rate_basis_points,
        total_minor_units, currency, placed_at, paid_at, cancelled_at, cancel_reason, updated_at
        """;

    private record OrderRow(
        UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName, String locationName,
        String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote, CurrencyCode currency,
        Instant placedAt, @Nullable Instant paidAt, @Nullable Instant cancelledAt, @Nullable CancelReason cancelReason,
        Instant updatedAt) {
    }

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    OrderRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public boolean insert(Order order) {
        var quote = order.quote();
        var delivery = order.delivery();
        var inserted = jdbc.update("""
            insert into cartordering.orders (%s)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (reference) do nothing
            """.formatted(ORDER_COLUMNS),
            order.id(), order.customerId(), order.businessId(), order.locationId(), order.businessDisplayName(),
            order.locationName(), order.reference(), order.status().name(), delivery.pin().latitude(),
            delivery.pin().longitude(), delivery.landmark(), delivery.label(), delivery.note(),
            quote.distanceMeters(), quote.subtotal().amountMinorUnits(), quote.deliveryFee().amountMinorUnits(),
            quote.commission().amountMinorUnits(), quote.commissionRateBasisPoints(), quote.total().amountMinorUnits(),
            quote.subtotal().currency().name(), Timestamp.from(order.placedAt()), timestampOf(order.paidAt()),
            timestampOf(order.cancelledAt()), cancelReasonName(order.cancelReason()), Timestamp.from(order.updatedAt()));
        if (inserted == 0) {
            return false;
        }
        var position = 0;
        for (var line : order.lines()) {
            jdbc.update("""
                insert into cartordering.order_line
                    (id, order_id, business_id, product_id, product_name, unit_price_minor_units, quantity,
                     line_total_minor_units, position)
                values (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                line.id(), order.id(), order.businessId(), line.productId(), line.productName(),
                line.unitPrice().amountMinorUnits(), line.quantity(), line.lineTotal().amountMinorUnits(), position++);
            for (var option : line.options()) {
                jdbc.update("""
                    insert into cartordering.order_line_option
                        (id, order_line_id, business_id, option_id, option_name, price_delta_minor_units)
                    values (?, ?, ?, ?, ?, ?)
                    """,
                    UUID.randomUUID(), line.id(), order.businessId(), option.optionId(), option.optionName(),
                    option.priceDelta().amountMinorUnits());
            }
        }
        return true;
    }

    @Override
    public boolean update(Order order, OrderStatus expectedStatus) {
        var affected = jdbc.update("""
            update cartordering.orders
            set status = ?, cancelled_at = ?, cancel_reason = ?, paid_at = ?, updated_at = ?
            where id = ? and customer_id = ? and status = ?
            """,
            order.status().name(), timestampOf(order.cancelledAt()), cancelReasonName(order.cancelReason()),
            timestampOf(order.paidAt()), Timestamp.from(order.updatedAt()), order.id(), order.customerId(),
            expectedStatus.name());
        return affected == 1;
    }

    @Override
    public Optional<Order> findByIdAndCustomerId(UUID orderId, UUID customerId) {
        var rows = jdbc.query(
            "select " + ORDER_COLUMNS + " from cartordering.orders where id = ? and customer_id = ?",
            OrderRepositoryImpl::mapRow, orderId, customerId);
        return ordersOf(rows).stream().findFirst();
    }

    @Override
    public Page<Order> findByCustomerId(UUID customerId, PageRequest pageRequest) {
        var rows = jdbc.query(
            "select " + ORDER_COLUMNS + " from cartordering.orders where customer_id = ? "
                + "order by placed_at desc, id limit ? offset ?",
            OrderRepositoryImpl::mapRow, customerId, pageRequest.size(), pageRequest.offset());
        var total = jdbc.queryForObject(
            "select count(*) from cartordering.orders where customer_id = ?", Long.class, customerId);
        return new Page<>(ordersOf(rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private static @Nullable String cancelReasonName(@Nullable CancelReason reason) {
        return reason == null ? null : reason.name();
    }

    private static @Nullable Timestamp timestampOf(@Nullable Instant instant) {
        return instant == null ? null : Timestamp.from(instant);
    }

    private static OrderRow mapRow(ResultSet rs, int rowNum) throws SQLException {
        var currency = CurrencyCode.valueOf(rs.getString("currency"));
        var quote = new OrderQuote(
            Money.of(rs.getLong("subtotal_minor_units"), currency),
            Money.of(rs.getLong("delivery_fee_minor_units"), currency),
            Money.of(rs.getLong("commission_minor_units"), currency),
            Money.of(rs.getLong("total_minor_units"), currency),
            rs.getInt("commission_rate_basis_points"),
            rs.getLong("distance_meters"));
        var delivery = new DeliveryAddress(
            GeoPoint.of(rs.getDouble("delivery_latitude"), rs.getDouble("delivery_longitude")),
            rs.getString("delivery_landmark"), rs.getString("delivery_label"), rs.getString("delivery_note"));
        var paid = rs.getTimestamp("paid_at");
        var cancelled = rs.getTimestamp("cancelled_at");
        var cancelReason = rs.getString("cancel_reason");
        return new OrderRow(
            (UUID) rs.getObject("id"), (UUID) rs.getObject("customer_id"), (UUID) rs.getObject("business_id"),
            (UUID) rs.getObject("location_id"), rs.getString("business_display_name"), rs.getString("location_name"),
            rs.getString("reference"), OrderStatus.valueOf(rs.getString("status")), delivery, quote, currency,
            rs.getTimestamp("placed_at").toInstant(), paid == null ? null : paid.toInstant(),
            cancelled == null ? null : cancelled.toInstant(),
            cancelReason == null ? null : CancelReason.valueOf(cancelReason), rs.getTimestamp("updated_at").toInstant());
    }

    private List<Order> ordersOf(List<OrderRow> rows) {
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
            select id, order_id, product_id, product_name, unit_price_minor_units, quantity, line_total_minor_units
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
                    optionsByLine.getOrDefault(lineId, List.of())));
            });
        Map<UUID, List<OrderLine>> lines = linesByOrder;
        return rows.stream()
            .map(row -> Order.reconstitute(
                row.id(), row.customerId(), row.businessId(), row.locationId(), row.businessDisplayName(),
                row.locationName(), row.reference(), row.status(), row.delivery(), row.quote(),
                lines.getOrDefault(row.id(), List.of()), row.placedAt(), row.paidAt(), null, null, null,
                null, row.cancelledAt(), row.cancelReason(), null, row.updatedAt()))
            .toList();
    }
}
