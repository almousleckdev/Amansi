package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderCustomerDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcOrderCustomerDataEraser implements OrderCustomerDataEraser {

    private final JdbcTemplate jdbc;

    JdbcOrderCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.update(
            "insert into cartordering.forgotten_customer (customer_id, forgotten_at) values (?, now()) on conflict do nothing",
            customerId);
        jdbc.update(
            "delete from cartordering.cart_line_option where cart_line_id in (select l.id from cartordering.cart_line l join cartordering.cart c on c.id = l.cart_id where c.customer_id = ?)",
            customerId);
        jdbc.update(
            "delete from cartordering.cart_line where cart_id in (select id from cartordering.cart where customer_id = ?)",
            customerId);
        jdbc.update(
            "delete from cartordering.cart where customer_id = ?",
            customerId);
        jdbc.update(
            "update cartordering.orders set delivery_recipient_name = null, delivery_recipient_phone = null, delivery_street = null, delivery_note = null, delivery_landmark = '', delivery_latitude = 0, delivery_longitude = 0 where kind = 'DELIVERY' and customer_id = ?",
            customerId);
    }
}
