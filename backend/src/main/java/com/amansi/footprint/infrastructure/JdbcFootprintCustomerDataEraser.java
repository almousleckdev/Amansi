package com.amansi.footprint.infrastructure;

import com.amansi.footprint.domain.FootprintCustomerDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcFootprintCustomerDataEraser implements FootprintCustomerDataEraser {

    private final JdbcTemplate jdbc;

    JdbcFootprintCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.update("delete from footprint.visit where customer_id = ?", customerId);
    }
}
