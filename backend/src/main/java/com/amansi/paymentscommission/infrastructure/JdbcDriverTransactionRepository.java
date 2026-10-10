package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.DriverTransaction;
import com.amansi.paymentscommission.domain.DriverTransactionRepository;
import com.amansi.paymentscommission.domain.TransactionKind;
import com.amansi.paymentscommission.domain.WithdrawalStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcDriverTransactionRepository implements DriverTransactionRepository {

    private static final String UNION = """
        select id, 'EARNING' as kind, order_reference as reference, amount_minor_units, currency,
               null::text as withdrawal_status, earned_at as occurred_at
        from paymentscommission.driver_earning where driver_id = ?
        union all
        select id, 'TIP', order_reference, amount_minor_units, currency, null::text, captured_at
        from paymentscommission.tip where driver_id = ? and status = 'CAPTURED'
        union all
        select id, 'WITHDRAWAL', provider, amount_minor_units, currency, status, requested_at
        from paymentscommission.driver_withdrawal where driver_id = ?
        """;

    private final JdbcTemplate jdbc;

    JdbcDriverTransactionRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Page<DriverTransaction> pageOf(UUID driverId, PageRequest pageRequest) {
        var total = jdbc.queryForObject("select count(*) from (" + UNION + ") t", Long.class, driverId, driverId, driverId);
        var items = jdbc.query(
            "select * from (" + UNION + ") t order by occurred_at desc, id limit ? offset ?",
            (rs, rowNum) -> {
                var status = rs.getString("withdrawal_status");
                return new DriverTransaction(
                    rs.getObject("id", UUID.class), TransactionKind.valueOf(rs.getString("kind")),
                    rs.getString("reference"),
                    Money.of(rs.getLong("amount_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
                    status == null ? null : WithdrawalStatus.valueOf(status), rs.getTimestamp("occurred_at").toInstant());
            },
            driverId, driverId, driverId, pageRequest.size(), pageRequest.offset());
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }
}
