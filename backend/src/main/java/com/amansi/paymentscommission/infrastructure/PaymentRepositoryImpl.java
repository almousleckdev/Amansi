package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.UUID;

@Repository
class PaymentRepositoryImpl implements PaymentRepository {

    private final JdbcTemplate jdbc;

    PaymentRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean insert(Payment payment) {
        return jdbc.update("""
            insert into paymentscommission.payment (%s)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict do nothing
            """.formatted(PaymentRows.COLUMNS),
            payment.id(), payment.orderId(), payment.customerId(), payment.businessId(),
            payment.amount().amountMinorUnits(), payment.amount().currency().name(), payment.status().name(),
            payment.provider(), payment.providerReference(), payment.refundReference(), payment.refundAttempt(),
            PaymentRows.timestampOf(payment.capturedAt()), PaymentRows.timestampOf(payment.refundedAt()),
            Timestamp.from(payment.createdAt()), Timestamp.from(payment.updatedAt())) == 1;
    }

    @Override
    public Optional<Payment> findByOrderIdAndCustomerId(UUID orderId, UUID customerId) {
        return jdbc.query(
                "select " + PaymentRows.COLUMNS
                    + " from paymentscommission.payment where order_id = ? and customer_id = ?",
                PaymentRows::map, orderId, customerId)
            .stream().findFirst();
    }
}
