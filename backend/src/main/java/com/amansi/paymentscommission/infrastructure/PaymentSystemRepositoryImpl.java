package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class PaymentSystemRepositoryImpl implements PaymentSystemRepository {

    private final JdbcTemplate admin;

    PaymentSystemRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate admin) {
        this.admin = admin;
    }

    @Override
    public Optional<Payment> findByProviderReferenceForUpdate(String reference) {
        return admin.query("select " + PaymentRows.COLUMNS
                + " from paymentscommission.payment where provider_reference = ? for update", PaymentRows::map, reference)
            .stream().findFirst();
    }

    @Override
    public Optional<Payment> findByIdForUpdate(UUID id) {
        return admin.query("select " + PaymentRows.COLUMNS
                + " from paymentscommission.payment where id = ? for update", PaymentRows::map, id)
            .stream().findFirst();
    }

    @Override
    public Optional<Payment> findById(UUID id) {
        return admin.query("select " + PaymentRows.COLUMNS + " from paymentscommission.payment where id = ?",
                PaymentRows::map, id)
            .stream().findFirst();
    }

    @Override
    public Optional<Payment> findByOrderId(UUID orderId) {
        return admin.query("select " + PaymentRows.COLUMNS + " from paymentscommission.payment where order_id = ?",
                PaymentRows::map, orderId)
            .stream().findFirst();
    }

    @Override
    public void save(Payment payment) {
        var affected = admin.update("""
            update paymentscommission.payment
            set status = ?, refund_reference = ?, refund_attempt = ?, captured_at = ?, refunded_at = ?, updated_at = ?
            where id = ?
            """, payment.status().name(), payment.refundReference(), payment.refundAttempt(),
            PaymentRows.timestampOf(payment.capturedAt()),
            PaymentRows.timestampOf(payment.refundedAt()), Timestamp.from(payment.updatedAt()), payment.id());
        if (affected != 1) {
            throw new IllegalStateException("payment was not saved");
        }
    }

    @Override
    public List<Payment> findByStatus(PaymentStatus status, int limit) {
        return admin.query("select " + PaymentRows.COLUMNS
                + " from paymentscommission.payment where status = ? order by created_at, id limit ?",
            PaymentRows::map, status.name(), limit);
    }

    @Override
    public List<Payment> findByStatusAfter(
            PaymentStatus status, @Nullable Instant afterCreatedAt, @Nullable UUID afterId, int limit) {
        if (afterCreatedAt == null || afterId == null) {
            return findByStatus(status, limit);
        }
        return admin.query("select " + PaymentRows.COLUMNS + """
                 from paymentscommission.payment
                where status = ? and (created_at, id) > (?, ?)
                order by created_at, id limit ?
                """, PaymentRows::map, status.name(), Timestamp.from(afterCreatedAt), afterId, limit);
    }

    @Override
    public Page<Payment> findPageByStatus(PaymentStatus status, PageRequest pageRequest) {
        var items = admin.query("select " + PaymentRows.COLUMNS
                + " from paymentscommission.payment where status = ? order by created_at, id limit ? offset ?",
            PaymentRows::map, status.name(), pageRequest.size(), pageRequest.offset());
        var total = admin.queryForObject(
            "select count(*) from paymentscommission.payment where status = ?", Long.class, status.name());
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public List<Payment> findStuckRefunds(Instant updatedBefore, int limit) {
        return admin.query("select " + PaymentRows.COLUMNS + """
                 from paymentscommission.payment
                where status = 'REFUND_PENDING' and refund_reference is null and updated_at < ?
                order by updated_at, id limit ?
                """, PaymentRows::map, Timestamp.from(updatedBefore), limit);
    }
}
