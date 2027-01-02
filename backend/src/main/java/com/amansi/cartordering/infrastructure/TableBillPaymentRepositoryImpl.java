package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.PayableTableBill;
import com.amansi.cartordering.domain.TableBillPayment;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableBillPaymentStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class TableBillPaymentRepositoryImpl implements TableBillPaymentRepository {

    private static final String SELECT_OPEN = """
        select b.id, b.business_id, b.visit_id, b.customer_id, b.amount_minor_units, b.currency, b.started_at,
               array(select order_id from cartordering.table_bill_payment_order o where o.bill_id = b.id) as order_ids
        from cartordering.table_bill_payment b
        where b.status = 'OPEN' and b.visit_id = any(?)
        """;

    private final JdbcTemplate jdbc;

    TableBillPaymentRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void insert(TableBillPayment payment) {
        jdbc.update("""
            insert into cartordering.table_bill_payment
                (id, business_id, visit_id, customer_id, amount_minor_units, currency, status, started_at)
            values (?, ?, ?, ?, ?, ?, 'OPEN', ?)
            """,
            payment.id(), payment.businessId(), payment.visitId(), payment.customerId(), payment.amount().amountMinorUnits(),
            payment.amount().currency().name(), Timestamp.from(payment.startedAt()));
        jdbc.batchUpdate("""
            insert into cartordering.table_bill_payment_order (bill_id, order_id, business_id, customer_id)
            values (?, ?, ?, ?)
            """,
            payment.orderIds().stream()
                .map(orderId -> new Object[] {payment.id(), orderId, payment.businessId(), payment.customerId()}).toList());
    }

    @Override
    public Optional<TableBillPayment> openOf(UUID visitId) {
        return openOfVisits(List.of(visitId)).stream().findFirst();
    }

    @Override
    public List<TableBillPayment> openOfVisits(Collection<UUID> visitIds) {
        return jdbc.query(SELECT_OPEN, TableBillPaymentRepositoryImpl::mapRow, (Object) visitIds.toArray(UUID[]::new));
    }

    @Override
    public Optional<PayableTableBill> findPayable(UUID customerId, UUID billId) {
        return jdbc.query("""
            select id, customer_id, business_id, amount_minor_units, currency, status
            from cartordering.table_bill_payment where id = ? and customer_id = ?
            """,
            (rs, rowNum) -> new PayableTableBill(
                rs.getObject("id", UUID.class), rs.getObject("customer_id", UUID.class),
                rs.getObject("business_id", UUID.class),
                Money.of(rs.getLong("amount_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
                TableBillPaymentStatus.valueOf(rs.getString("status"))), billId, customerId)
            .stream().findFirst();
    }

    @Override
    public void cancelOpenOf(UUID visitId, Instant now) {
        jdbc.update(
            "update cartordering.table_bill_payment set status = 'CANCELLED', closed_at = ? where visit_id = ? and status = 'OPEN'",
            Timestamp.from(now), visitId);
    }

    private static TableBillPayment mapRow(ResultSet rs, int rowNum) throws SQLException {
        return new TableBillPayment(
            rs.getObject("id", UUID.class), rs.getObject("business_id", UUID.class), rs.getObject("visit_id", UUID.class),
            rs.getObject("customer_id", UUID.class),
            Money.of(rs.getLong("amount_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
            rs.getTimestamp("started_at").toInstant(), Set.of((UUID[]) rs.getArray("order_ids").getArray()));
    }
}
