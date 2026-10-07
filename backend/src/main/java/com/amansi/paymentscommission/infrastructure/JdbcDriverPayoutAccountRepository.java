package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.DriverPayoutAccount;
import com.amansi.paymentscommission.domain.DriverPayoutAccountRepository;
import com.amansi.paymentscommission.domain.PayoutProvider;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcDriverPayoutAccountRepository implements DriverPayoutAccountRepository {

    private final JdbcTemplate jdbc;

    JdbcDriverPayoutAccountRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<DriverPayoutAccount> find(UUID driverId) {
        return jdbc.query(
                "select driver_id, provider, account_reference, updated_at from paymentscommission.driver_payout_account where driver_id = ?",
                (rs, rowNum) -> new DriverPayoutAccount(
                    rs.getObject("driver_id", UUID.class), PayoutProvider.valueOf(rs.getString("provider")),
                    rs.getString("account_reference"), rs.getTimestamp("updated_at").toInstant()),
                driverId)
            .stream().findFirst();
    }

    @Override
    public void save(DriverPayoutAccount account) {
        jdbc.update("""
            insert into paymentscommission.driver_payout_account (driver_id, provider, account_reference, updated_at)
            values (?, ?, ?, ?)
            on conflict (driver_id) do update
            set provider = excluded.provider, account_reference = excluded.account_reference,
                updated_at = excluded.updated_at
            """,
            account.driverId(), account.provider().name(), account.accountReference(),
            Timestamp.from(account.updatedAt()));
    }
}
