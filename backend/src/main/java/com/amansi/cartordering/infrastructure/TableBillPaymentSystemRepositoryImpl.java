package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.PaidTableBill;
import com.amansi.cartordering.domain.TableBillPaymentSystemRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class TableBillPaymentSystemRepositoryImpl implements TableBillPaymentSystemRepository {

    private final JdbcTemplate admin;

    TableBillPaymentSystemRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate admin) {
        this.admin = admin;
    }

    @Override
    public Optional<PaidTableBill> markPaid(UUID billId, Instant now) {
        var paid = admin.query("""
            update cartordering.table_bill_payment b set status = 'PAID', closed_at = ?
            from cartordering.table_visit v
            where b.id = ? and b.status = 'OPEN' and v.id = b.visit_id
            returning b.business_id, b.visit_id, v.table_number
            """,
            (rs, rowNum) -> new PaidTableBill(
                rs.getObject("business_id", UUID.class), rs.getObject("visit_id", UUID.class), rs.getInt("table_number")),
            Timestamp.from(now), billId).stream().findFirst();
        paid.ifPresent(bill -> payOrdersOf(billId, now));
        return paid;
    }

    @Override
    public Optional<UUID> visitOf(UUID billId) {
        return admin.queryForList(
            "select visit_id from cartordering.table_bill_payment where id = ?", UUID.class, billId).stream().findFirst();
    }

    @Override
    public Set<UUID> cancelledAmong(Set<UUID> billIds) {
        return Set.copyOf(admin.queryForList(
            "select id from cartordering.table_bill_payment where status = 'CANCELLED' and id = any(?)", UUID.class,
            (Object) billIds.toArray(UUID[]::new)));
    }

    @Override
    public int cancelStartedBefore(Instant startedBefore, Instant now) {
        return admin.update(
            "update cartordering.table_bill_payment set status = 'CANCELLED', closed_at = ? where status = 'OPEN' and started_at < ?",
            Timestamp.from(now), Timestamp.from(startedBefore));
    }

    private void payOrdersOf(UUID billId, Instant now) {
        var covered = admin.queryForObject(
            "select count(*) from cartordering.table_bill_payment_order where bill_id = ?", Integer.class, billId);
        var changed = admin.update("""
            update cartordering.orders set payment_method = 'APP', paid_at = ?, updated_at = ?
            where id in (select order_id from cartordering.table_bill_payment_order where bill_id = ?)
                and kind = 'TABLE' and payment_method = 'CASH' and status = 'SERVED' and paid_at is null
            """, Timestamp.from(now), Timestamp.from(now), billId);
        if (!Objects.equals(covered, changed)) {
            throw new IllegalStateException("every order of a bill is paid at once");
        }
    }
}
