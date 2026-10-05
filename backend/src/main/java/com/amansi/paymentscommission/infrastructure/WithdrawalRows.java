package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.DriverWithdrawal;
import com.amansi.paymentscommission.domain.PayoutProvider;
import com.amansi.paymentscommission.domain.WithdrawalStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.RowMapper;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;

final class WithdrawalRows {

    static final String COLUMNS = """
        id, driver_id, amount_minor_units, currency, status, provider, account_reference, requested_at,
        resolved_at, resolved_by, reject_reason
        """;

    static final RowMapper<DriverWithdrawal> MAPPER = WithdrawalRows::map;

    private WithdrawalRows() {
    }

    private static DriverWithdrawal map(ResultSet rs, int rowNum) throws SQLException {
        var resolvedAt = rs.getTimestamp("resolved_at");
        return DriverWithdrawal.reconstitute(
            rs.getObject("id", UUID.class), rs.getObject("driver_id", UUID.class),
            Money.of(rs.getLong("amount_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
            WithdrawalStatus.valueOf(rs.getString("status")), PayoutProvider.valueOf(rs.getString("provider")),
            rs.getString("account_reference"), rs.getTimestamp("requested_at").toInstant(),
            resolvedAt == null ? null : resolvedAt.toInstant(), rs.getObject("resolved_by", UUID.class),
            rs.getString("reject_reason"));
    }
}
