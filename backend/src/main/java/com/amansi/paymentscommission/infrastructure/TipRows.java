package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.Tip;
import com.amansi.paymentscommission.domain.TipStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.RowMapper;

import java.util.UUID;

final class TipRows {

    static final String COLUMNS = """
        id, order_id, order_reference, customer_id, driver_id, business_id, business_name, amount_minor_units, currency,
        status, provider, provider_reference, captured_at, created_at, updated_at
        """;

    static final RowMapper<Tip> MAPPER = (rs, rowNum) -> {
        var capturedAt = rs.getTimestamp("captured_at");
        return Tip.reconstitute(
            rs.getObject("id", UUID.class), rs.getObject("order_id", UUID.class), rs.getString("order_reference"),
            rs.getObject("customer_id", UUID.class), rs.getObject("driver_id", UUID.class),
            rs.getObject("business_id", UUID.class), rs.getString("business_name"),
            Money.of(rs.getLong("amount_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
            TipStatus.valueOf(rs.getString("status")), rs.getString("provider"), rs.getString("provider_reference"),
            capturedAt == null ? null : capturedAt.toInstant(), rs.getTimestamp("created_at").toInstant(),
            rs.getTimestamp("updated_at").toInstant());
    };

    private TipRows() {
    }
}
