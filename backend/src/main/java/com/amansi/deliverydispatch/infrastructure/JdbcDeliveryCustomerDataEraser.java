package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DeliveryCustomerDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcDeliveryCustomerDataEraser implements DeliveryCustomerDataEraser {

    private final JdbcTemplate jdbc;

    JdbcDeliveryCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.update(
            "update deliverydispatch.delivery_task set recipient_name = null, recipient_phone = null, dropoff_street = null, dropoff_note = null, dropoff_landmark = '', dropoff_latitude = 0, dropoff_longitude = 0 where customer_id = ?",
            customerId);
    }
}
