package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

final class OrderLineRows {

    private OrderLineRows() {
    }

    static Map<UUID, List<OrderLine>> linesOf(NamedParameterJdbcTemplate named, Map<UUID, CurrencyCode> currencies) {
        var linesByOrder = new HashMap<UUID, List<OrderLine>>();
        if (currencies.isEmpty()) {
            return linesByOrder;
        }
        var ids = new MapSqlParameterSource("ids", currencies.keySet());
        var options = optionsOf(named, ids, currencies);
        named.query("""
            select id, order_id, product_id, product_name, unit_price_minor_units, quantity, line_total_minor_units,
                   image_url, discount_minor_units, promotion_id
            from cartordering.order_line
            where order_id in (:ids)
            order by position, id
            """,
            ids,
            (RowCallbackHandler) rs -> {
                var lineId = (UUID) rs.getObject("id");
                var orderId = (UUID) rs.getObject("order_id");
                var currency = currencies.get(orderId);
                linesByOrder.computeIfAbsent(orderId, key -> new ArrayList<>()).add(new OrderLine(
                    lineId, (UUID) rs.getObject("product_id"), rs.getString("product_name"),
                    Money.of(rs.getLong("unit_price_minor_units"), currency), rs.getInt("quantity"),
                    Money.of(rs.getLong("line_total_minor_units"), currency),
                    options.getOrDefault(lineId, List.of()), rs.getString("image_url"),
                    Money.of(rs.getLong("discount_minor_units"), currency), (UUID) rs.getObject("promotion_id")));
            });
        return linesByOrder;
    }

    private static Map<UUID, List<OrderLineOption>> optionsOf(
            NamedParameterJdbcTemplate named, MapSqlParameterSource ids, Map<UUID, CurrencyCode> currencies) {
        var optionsByLine = new HashMap<UUID, List<OrderLineOption>>();
        named.query("""
            select l.order_id, o.order_line_id, o.option_id, o.option_name, o.price_delta_minor_units
            from cartordering.order_line_option o
            join cartordering.order_line l on l.id = o.order_line_id
            where l.order_id in (:ids)
            order by o.option_name, o.id
            """,
            ids,
            (RowCallbackHandler) rs -> optionsByLine
                .computeIfAbsent((UUID) rs.getObject("order_line_id"), key -> new ArrayList<>())
                .add(new OrderLineOption(
                    (UUID) rs.getObject("option_id"), rs.getString("option_name"),
                    Money.of(rs.getLong("price_delta_minor_units"), currencies.get((UUID) rs.getObject("order_id"))))));
        return optionsByLine;
    }

    static void insert(JdbcTemplate jdbc, UUID orderId, UUID businessId, List<OrderLine> lines) {
        var position = 0;
        for (var line : lines) {
            jdbc.update("""
                insert into cartordering.order_line
                    (id, order_id, business_id, product_id, product_name, unit_price_minor_units, quantity,
                     line_total_minor_units, position, image_url, discount_minor_units, promotion_id)
                values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                line.id(), orderId, businessId, line.productId(), line.productName(),
                line.unitPrice().amountMinorUnits(), line.quantity(), line.lineTotal().amountMinorUnits(), position++,
                line.imageUrl(), line.discount().amountMinorUnits(), line.promotionId());
            for (var option : line.options()) {
                jdbc.update("""
                    insert into cartordering.order_line_option
                        (id, order_line_id, business_id, option_id, option_name, price_delta_minor_units)
                    values (?, ?, ?, ?, ?, ?)
                    """,
                    UUID.randomUUID(), line.id(), businessId, option.optionId(), option.optionName(),
                    option.priceDelta().amountMinorUnits());
            }
        }
    }
}
