package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.DriverPayoutDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcDriverPayoutDataEraser implements DriverPayoutDataEraser {

    private final JdbcTemplate jdbc;

    JdbcDriverPayoutDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID driverId) {
        jdbc.update("delete from paymentscommission.driver_payout_account where driver_id = ?", driverId);
        jdbc.update("update paymentscommission.driver_withdrawal set account_reference = '' where driver_id = ?", driverId);
    }
}
