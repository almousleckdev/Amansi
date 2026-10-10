package com.amansi.addressesgeo.infrastructure;

import com.amansi.addressesgeo.domain.AddressCustomerDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcAddressCustomerDataEraser implements AddressCustomerDataEraser {

    private final JdbcTemplate jdbc;

    JdbcAddressCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.update(
            "delete from addressesgeo.customer_address where customer_id = ?",
            customerId);
    }
}
