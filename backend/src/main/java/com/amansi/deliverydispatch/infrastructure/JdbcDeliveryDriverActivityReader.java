package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DeliveryDriverActivityReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcDeliveryDriverActivityReader implements DeliveryDriverActivityReader {

    private final JdbcTemplate jdbc;

    JdbcDeliveryDriverActivityReader(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean hasOpenWork(UUID driverId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from deliverydispatch.delivery_task where driver_id = ? and status in ('ASSIGNED', 'EN_ROUTE_TO_VENDOR', 'ARRIVED_AT_VENDOR', 'PICKED_UP', 'EN_ROUTE_TO_CUSTOMER', 'ARRIVED_AT_CUSTOMER'))",
            Boolean.class, driverId));
    }
}
