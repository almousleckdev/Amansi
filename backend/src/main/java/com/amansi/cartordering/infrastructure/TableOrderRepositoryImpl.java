package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableOrderStatus;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.sql.Types;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static com.amansi.cartordering.infrastructure.OrderRows.timestampOf;

@Repository
class TableOrderRepositoryImpl implements TableOrderRepository {

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    TableOrderRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public boolean insert(TableOrder order, UUID requestId) {
        var total = order.total().amountMinorUnits();
        var inserted = jdbc.update("""
            insert into cartordering.orders
                (id, kind, payment_method, visit_id, customer_id, business_id, location_id, business_display_name,
                 location_name, business_logo_url, reference, status, subtotal_minor_units, delivery_fee_minor_units,
                 commission_minor_units, driver_fee_minor_units, total_minor_units, currency, placed_at, updated_at, request_id)
            values (?, 'TABLE', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 0, 0, ?, ?, ?, ?, ?)
            on conflict (reference) do nothing
            """,
            order.id(), order.payment().name(), order.visitId(), order.customerId(), order.businessId(), order.locationId(),
            order.businessDisplayName(), order.locationName(), order.businessLogoUrl(), order.reference(),
            order.status().name(), total, total, order.total().currency().name(), Timestamp.from(order.placedAt()),
            Timestamp.from(order.progress().updatedAt()), requestId);
        if (inserted == 0) {
            return false;
        }
        OrderLineRows.insert(jdbc, order.id(), order.businessId(), order.lines());
        return true;
    }

    @Override
    public Optional<TableOrder> find(UUID orderId) {
        return read(TableOrderRows.SELECT + " where id = ? and kind = 'TABLE'", orderId).stream().findFirst();
    }

    @Override
    public Optional<TableOrder> findByRequestId(UUID customerId, UUID requestId) {
        return read(
            TableOrderRows.SELECT + " where customer_id = ? and request_id = ? and kind = 'TABLE'", customerId, requestId)
            .stream().findFirst();
    }

    @Override
    public List<TableOrder> ofVisits(Collection<UUID> visitIds) {
        if (visitIds.isEmpty()) {
            return List.of();
        }
        return TableOrderRows.withLines(named, named.query(
            TableOrderRows.SELECT + " where visit_id in (:ids) order by placed_at, id",
            new MapSqlParameterSource("ids", visitIds), TableOrderRows::map));
    }

    @Override
    public List<TableOrder> inProgress() {
        return read(TableOrderRows.SELECT
            + " where kind = 'TABLE' and status in ('PLACED', 'ACCEPTED', 'PREPARING') order by placed_at, id");
    }

    @Override
    public boolean update(TableOrder order, TableOrderStatus expectedStatus) {
        var progress = order.progress();
        return jdbc.update("""
            update cartordering.orders
            set status = ?, accepted_at = ?, preparing_at = ?, served_at = ?, rejected_at = ?, cancelled_at = ?,
                cancel_reason = ?, status_reason = ?, updated_at = ?
            where id = ? and kind = 'TABLE' and status = ?
            """,
            progress.status().name(), timestampOf(progress.acceptedAt()), timestampOf(progress.preparingAt()),
            timestampOf(progress.servedAt()), timestampOf(progress.rejectedAt()), timestampOf(progress.cancelledAt()),
            OrderRows.cancelReasonName(progress.cancelReason()), progress.statusReason(),
            Timestamp.from(progress.updatedAt()), order.id(), expectedStatus.name()) == 1;
    }

    @Override
    public void markCollected(Collection<UUID> orderIds, Instant collectedAt) {
        setPaid(orderIds, collectedAt, collectedAt);
    }

    @Override
    public void markNotCollected(Collection<UUID> orderIds, Instant now) {
        setPaid(orderIds, null, now);
    }

    private void setPaid(Collection<UUID> orderIds, @Nullable Instant paidAt, Instant now) {
        var changed = named.update("""
            update cartordering.orders set paid_at = :paidAt, updated_at = :now
            where id in (:ids) and kind = 'TABLE' and payment_method = 'CASH'
                and (paid_at is null) = (cast(:paidAt as timestamptz) is not null)
            """,
            new MapSqlParameterSource("ids", orderIds).addValue("paidAt", timestampOf(paidAt), Types.TIMESTAMP)
                .addValue("now", Timestamp.from(now)));
        if (changed != orderIds.size()) {
            throw new IllegalStateException("every order of a cash collection changes at once");
        }
    }

    private List<TableOrder> read(String sql, Object... parameters) {
        return TableOrderRows.withLines(named, jdbc.query(sql, TableOrderRows::map, parameters));
    }
}
