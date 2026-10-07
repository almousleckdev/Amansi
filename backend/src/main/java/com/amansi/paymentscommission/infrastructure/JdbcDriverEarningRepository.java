package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.DriverEarningRepository;
import com.amansi.paymentscommission.domain.PeriodEarnings;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Repository
class JdbcDriverEarningRepository implements DriverEarningRepository {

    private final JdbcTemplate jdbc;

    JdbcDriverEarningRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean recordIfAbsent(
            UUID driverId, UUID deliveryTaskId, String orderReference, Money amount, Instant earnedAt) {
        return jdbc.update("""
            insert into paymentscommission.driver_earning
                (id, driver_id, delivery_task_id, order_reference, amount_minor_units, currency, earned_at)
            values (?, ?, ?, ?, ?, ?, ?)
            on conflict (delivery_task_id) do nothing
            """,
            UUID.randomUUID(), driverId, deliveryTaskId, orderReference, amount.amountMinorUnits(),
            amount.currency().name(), Timestamp.from(earnedAt)) == 1;
    }

    @Override
    public PeriodEarnings earnedBetween(UUID driverId, Instant from, Instant to) {
        return jdbc.queryForObject("""
            select count(*) as deliveries, coalesce(sum(amount_minor_units), 0) as earning
            from paymentscommission.driver_earning
            where driver_id = ? and earned_at >= ? and earned_at < ?
            """,
            (rs, rowNum) -> new PeriodEarnings(rs.getInt("deliveries"), rs.getLong("earning")),
            driverId, Timestamp.from(from), Timestamp.from(to));
    }
}
