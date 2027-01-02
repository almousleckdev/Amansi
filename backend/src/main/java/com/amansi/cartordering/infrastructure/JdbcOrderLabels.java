package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderLabel;
import com.amansi.cartordering.domain.OrderLabels;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

abstract class JdbcOrderLabels implements OrderLabels {

    private final NamedParameterJdbcTemplate jdbc;

    JdbcOrderLabels(JdbcTemplate jdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public Map<UUID, OrderLabel> labelsOf(Collection<UUID> orderIds) {
        var labels = new HashMap<UUID, OrderLabel>();
        if (orderIds.isEmpty()) {
            return labels;
        }
        jdbc.query("""
            select o.id, o.reference, o.business_display_name, o.subtotal_minor_units, o.delivery_fee_minor_units,
                   o.commission_minor_units, o.total_minor_units
            from cartordering.orders o
            where o.id in (:ids)
            union all
            select b.id, string_agg(o.reference, ', ' order by o.placed_at, o.id), min(o.business_display_name),
                   b.amount_minor_units, 0, 0, b.amount_minor_units
            from cartordering.table_bill_payment b
            join cartordering.table_bill_payment_order c on c.bill_id = b.id
            join cartordering.orders o on o.id = c.order_id
            where b.id in (:ids)
            group by b.id
            """,
            new MapSqlParameterSource("ids", orderIds),
            rs -> {
                labels.put((UUID) rs.getObject("id"), new OrderLabel(
                    rs.getString("reference"), rs.getString("business_display_name"),
                    rs.getLong("subtotal_minor_units"), rs.getLong("delivery_fee_minor_units"),
                    rs.getLong("commission_minor_units"), rs.getLong("total_minor_units")));
            });
        return labels;
    }
}
