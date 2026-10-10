package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.DriverBalance;
import com.amansi.paymentscommission.domain.DriverBalanceRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcDriverBalanceRepository implements DriverBalanceRepository {

    private final JdbcTemplate jdbc;

    JdbcDriverBalanceRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void lockDriver(UUID driverId) {
        jdbc.queryForObject("select pg_advisory_xact_lock(hashtextextended(?, 0))::text", String.class, driverId.toString());
    }

    @Override
    public DriverBalance balanceOf(UUID driverId) {
        return jdbc.queryForObject("""
            select
                (select coalesce(sum(amount_minor_units), 0) from paymentscommission.driver_earning
                  where driver_id = ?)
                + (select coalesce(sum(amount_minor_units), 0) from paymentscommission.tip
                  where driver_id = ? and status = 'CAPTURED') as earned,
                (select coalesce(sum(amount_minor_units), 0) from paymentscommission.driver_withdrawal
                  where driver_id = ? and status = 'PAID') as paid_out,
                (select coalesce(sum(amount_minor_units), 0) from paymentscommission.driver_withdrawal
                  where driver_id = ? and status = 'REQUESTED') as pending
            """,
            (rs, rowNum) -> new DriverBalance(rs.getLong("earned"), rs.getLong("paid_out"), rs.getLong("pending")),
            driverId, driverId, driverId, driverId);
    }
}
