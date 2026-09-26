package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

final class PaymentRows {

    static final String COLUMNS = """
        id, order_id, customer_id, business_id, amount_minor_units, currency, status, provider, provider_reference,
        refund_reference, refund_attempt, captured_at, refunded_at, created_at, updated_at
        """;

    private PaymentRows() {
    }

    static Payment map(ResultSet rs, int rowNum) throws SQLException {
        return Payment.reconstitute(
            rs.getObject("id", UUID.class),
            rs.getObject("order_id", UUID.class),
            rs.getObject("customer_id", UUID.class),
            rs.getObject("business_id", UUID.class),
            Money.of(rs.getLong("amount_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
            PaymentStatus.valueOf(rs.getString("status")),
            rs.getString("provider"),
            rs.getString("provider_reference"),
            rs.getString("refund_reference"),
            rs.getInt("refund_attempt"),
            instantOf(rs.getTimestamp("captured_at")),
            instantOf(rs.getTimestamp("refunded_at")),
            rs.getTimestamp("created_at").toInstant(),
            rs.getTimestamp("updated_at").toInstant());
    }

    static @Nullable Timestamp timestampOf(@Nullable Instant instant) {
        return instant == null ? null : Timestamp.from(instant);
    }

    private static @Nullable Instant instantOf(@Nullable Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toInstant();
    }
}
