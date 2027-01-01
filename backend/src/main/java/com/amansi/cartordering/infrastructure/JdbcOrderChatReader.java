package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderChatReader;
import com.amansi.cartordering.domain.OrderChatSnapshot;
import com.amansi.cartordering.domain.OrderStatus;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcOrderChatReader implements OrderChatReader {

    private static final String COLUMNS =
        "id, reference, customer_id, business_id, business_display_name, status from cartordering.orders";
    private static final String ACTIVE =
        "kind = 'DELIVERY' and status in ('PLACED', 'ACCEPTED', 'PREPARING', 'READY_FOR_PICKUP')";
    private static final RowMapper<OrderChatSnapshot> MAPPER = (rs, rowNum) -> new OrderChatSnapshot(
        rs.getObject("id", UUID.class), rs.getString("reference"), rs.getObject("customer_id", UUID.class),
        rs.getObject("business_id", UUID.class), rs.getString("business_display_name"),
        OrderStatus.valueOf(rs.getString("status")));

    private final JdbcTemplate jdbc;

    JdbcOrderChatReader(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = adminJdbc;
    }

    @Override
    public Optional<OrderChatSnapshot> find(UUID orderId) {
        return jdbc.query("select " + COLUMNS + " where kind = 'DELIVERY' and id = ?", MAPPER, orderId).stream().findFirst();
    }

    @Override
    public List<OrderChatSnapshot> activeOfCustomer(UUID customerId) {
        return jdbc.query(
            "select " + COLUMNS + " where customer_id = ? and " + ACTIVE + " order by placed_at desc", MAPPER, customerId);
    }

    @Override
    public List<OrderChatSnapshot> activeOfBusiness(UUID businessId) {
        return jdbc.query(
            "select " + COLUMNS + " where business_id = ? and " + ACTIVE + " order by placed_at desc", MAPPER, businessId);
    }
}
