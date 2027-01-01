package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@Repository
class OrderRepositoryImpl implements OrderRepository {

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    OrderRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public boolean insert(Order order, @Nullable UUID requestId) {
        var quote = order.quote();
        var delivery = order.delivery();
        var inserted = jdbc.update("""
            insert into cartordering.orders (%s, request_id)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (reference) do nothing
            """.formatted(OrderRows.COLUMNS),
            order.id(), order.customerId(), order.businessId(), order.locationId(), order.businessDisplayName(),
            order.locationName(), order.businessLogoUrl(), order.reference(), order.status().name(), delivery.pin().latitude(),
            delivery.pin().longitude(), delivery.landmark(), delivery.label(), delivery.note(),
            delivery.recipientName(), delivery.recipientPhone(), delivery.street(), delivery.neighborhood(),
            delivery.city(), delivery.buildingDetails(),
            quote.distanceMeters(), quote.subtotal().amountMinorUnits(), quote.deliveryFee().amountMinorUnits(),
            quote.commission().amountMinorUnits(), quote.driverFee().amountMinorUnits(), quote.total().amountMinorUnits(),
            quote.subtotal().currency().name(), Timestamp.from(order.placedAt()), OrderRows.timestampOf(order.paidAt()),
            OrderRows.timestampOf(order.acceptedAt()), OrderRows.timestampOf(order.preparingAt()),
            OrderRows.timestampOf(order.readyAt()), OrderRows.timestampOf(order.deliveredAt()),
            OrderRows.timestampOf(order.rejectedAt()), OrderRows.timestampOf(order.cancelledAt()),
            OrderRows.cancelReasonName(order.cancelReason()), order.statusReason(), order.preparationMinutes(),
            OrderRows.timestampOf(order.expediteRequestedAt()), Timestamp.from(order.updatedAt()),
            quote.discount().amountMinorUnits(), fundedBy(order, true), fundedBy(order, false), requestId);
        if (inserted == 0) {
            return false;
        }
        for (var discount : order.discounts()) {
            jdbc.update("""
                insert into cartordering.order_discount
                    (id, order_id, business_id, source_type, source_id, source_label, target, amount_minor_units,
                     platform_funded_minor_units, vendor_funded_minor_units)
                values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                UUID.randomUUID(), order.id(), order.businessId(), discount.source().name(), discount.sourceId(),
                discount.label(), discount.target().name(), discount.amount().amountMinorUnits(),
                discount.platformFunded().amountMinorUnits(), discount.vendorFunded().amountMinorUnits());
        }
        var position = 0;
        for (var line : order.lines()) {
            jdbc.update("""
                insert into cartordering.order_line
                    (id, order_id, business_id, product_id, product_name, unit_price_minor_units, quantity,
                     line_total_minor_units, position, image_url, discount_minor_units, promotion_id)
                values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                line.id(), order.id(), order.businessId(), line.productId(), line.productName(),
                line.unitPrice().amountMinorUnits(), line.quantity(), line.lineTotal().amountMinorUnits(), position++,
                line.imageUrl(), line.discount().amountMinorUnits(), line.promotionId());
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

    private static long fundedBy(Order order, boolean platform) {
        return order.discounts().stream()
            .mapToLong(discount -> (platform ? discount.platformFunded() : discount.vendorFunded()).amountMinorUnits())
            .sum();
    }

    @Override
    public boolean existsByCustomerId(UUID customerId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from cartordering.orders where customer_id = ?)", Boolean.class, customerId));
    }

    @Override
    public boolean existsByCustomerIdAndBusinessId(UUID customerId, UUID businessId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from cartordering.orders where customer_id = ? and business_id = ?)", Boolean.class,
            customerId, businessId));
    }

    @Override
    public boolean update(Order order, OrderStatus expectedStatus) {
        var affected = jdbc.update("""
            update cartordering.orders
            set status = ?, paid_at = ?, accepted_at = ?, preparing_at = ?, ready_at = ?, delivered_at = ?,
                rejected_at = ?, cancelled_at = ?, cancel_reason = ?, status_reason = ?, preparation_minutes = ?,
                expedite_requested_at = ?, delivery_landmark = ?, delivery_note = ?, delivery_recipient_name = ?,
                delivery_recipient_phone = ?, delivery_street = ?, delivery_neighborhood = ?, delivery_city = ?,
                delivery_building_details = ?, updated_at = ?
            where id = ? and customer_id = ? and status = ?
            """,
            order.status().name(), OrderRows.timestampOf(order.paidAt()), OrderRows.timestampOf(order.acceptedAt()),
            OrderRows.timestampOf(order.preparingAt()), OrderRows.timestampOf(order.readyAt()),
            OrderRows.timestampOf(order.deliveredAt()), OrderRows.timestampOf(order.rejectedAt()),
            OrderRows.timestampOf(order.cancelledAt()), OrderRows.cancelReasonName(order.cancelReason()),
            order.statusReason(), order.preparationMinutes(), OrderRows.timestampOf(order.expediteRequestedAt()),
            order.delivery().landmark(), order.delivery().note(), order.delivery().recipientName(),
            order.delivery().recipientPhone(), order.delivery().street(), order.delivery().neighborhood(),
            order.delivery().city(), order.delivery().buildingDetails(), Timestamp.from(order.updatedAt()),
            order.id(), order.customerId(),
            expectedStatus.name());
        return affected == 1;
    }

    @Override
    public Optional<Order> findByIdAndCustomerId(UUID orderId, UUID customerId) {
        var rows = jdbc.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where id = ? and customer_id = ?",
            OrderRows::map, orderId, customerId);
        return OrderRows.hydrate(named, rows).stream().findFirst();
    }

    @Override
    public Optional<Order> findByRequestId(UUID customerId, UUID requestId) {
        var rows = jdbc.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where customer_id = ? and request_id = ?",
            OrderRows::map, customerId, requestId);
        return OrderRows.hydrate(named, rows).stream().findFirst();
    }

    @Override
    public Page<Order> findByCustomerId(UUID customerId, boolean includeRemoved, PageRequest pageRequest) {
        var visibility = includeRemoved ? "" : " and removed_from_customer_history_at is null";
        var rows = jdbc.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where customer_id = ?" + visibility
                + " order by placed_at desc, id limit ? offset ?",
            OrderRows::map, customerId, pageRequest.size(), pageRequest.offset());
        var total = jdbc.queryForObject(
            "select count(*) from cartordering.orders where customer_id = ?" + visibility, Long.class, customerId);
        return new Page<>(OrderRows.hydrate(named, rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public boolean removeFromCustomerHistory(UUID orderId, UUID customerId, Instant now) {
        return jdbc.update("""
            update cartordering.orders
            set removed_from_customer_history_at = coalesce(removed_from_customer_history_at, ?)
            where id = ? and customer_id = ?
            """, Timestamp.from(now), orderId, customerId) == 1;
    }
}
