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
