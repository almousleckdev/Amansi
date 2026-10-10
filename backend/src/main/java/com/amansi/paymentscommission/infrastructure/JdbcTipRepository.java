package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.Tip;
import com.amansi.paymentscommission.domain.TipRepository;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcTipRepository implements TipRepository {

    private final JdbcTemplate jdbc;

    JdbcTipRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean insert(Tip tip) {
        return jdbc.update("""
            insert into paymentscommission.tip
                (id, order_id, order_reference, customer_id, driver_id, business_id, business_name, amount_minor_units,
                 currency, status, provider, provider_reference, captured_at, created_at, updated_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, null, ?, ?)
            on conflict do nothing
            """,
            tip.id(), tip.orderId(), tip.orderReference(), tip.customerId(), tip.driverId(), tip.businessId(),
            tip.businessName(), tip.amount().amountMinorUnits(), tip.amount().currency().name(), tip.status().name(),
            tip.provider(), tip.providerReference(), Timestamp.from(tip.createdAt()),
            Timestamp.from(tip.updatedAt())) == 1;
    }

    @Override
    public Optional<Tip> findCurrent(UUID orderId, UUID customerId) {
        return jdbc.query(
            "select " + TipRows.COLUMNS + """
                from paymentscommission.tip where order_id = ? and customer_id = ?
                order by case status when 'CAPTURED' then 0 when 'PENDING' then 1 else 2 end, created_at desc
                limit 1
                """,
            TipRows.MAPPER, orderId, customerId).stream().findFirst();
    }

    @Override
    public Page<Tip> pageOfCaptured(UUID customerId, PageRequest pageRequest) {
        var items = jdbc.query(
            "select " + TipRows.COLUMNS + """
                from paymentscommission.tip where customer_id = ? and status = 'CAPTURED'
                order by captured_at desc, id limit ? offset ?
                """,
            TipRows.MAPPER, customerId, pageRequest.size(), pageRequest.offset());
        var total = jdbc.queryForObject(
            "select count(*) from paymentscommission.tip where customer_id = ? and status = 'CAPTURED'", Long.class,
            customerId);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public long tipsOfDriverBetween(UUID driverId, Instant from, Instant to) {
        var total = jdbc.queryForObject("""
            select coalesce(sum(amount_minor_units), 0) from paymentscommission.tip
            where driver_id = ? and status = 'CAPTURED' and captured_at >= ? and captured_at < ?
            """,
            Long.class, driverId, Timestamp.from(from), Timestamp.from(to));
        return total == null ? 0 : total;
    }
}
