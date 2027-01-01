package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.VendorOrderRepository;
import com.amansi.cartordering.domain.VendorOrderSort;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class VendorOrderRepositoryImpl implements VendorOrderRepository {

    private static final String NOT_UNPAID = "kind = 'DELIVERY' and status <> 'PENDING_PAYMENT'";

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    VendorOrderRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public Optional<Order> findById(UUID orderId) {
        var rows = jdbc.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where id = ? and " + NOT_UNPAID,
            OrderRows::map, orderId);
        return OrderRows.hydrate(named, rows).stream().findFirst();
    }

    @Override
    public Page<Order> list(Set<OrderStatus> statuses, VendorOrderSort sort, PageRequest pageRequest) {
        if (statuses.isEmpty()) {
            return new Page<>(List.of(), pageRequest.page(), pageRequest.size(), 0);
        }
        var names = statuses.stream().map(Enum::name).toList();
        var direction = sort == VendorOrderSort.OLDEST ? "asc" : "desc";
        var parameters = new MapSqlParameterSource("statuses", names)
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        var rows = named.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where status in (:statuses) and " + NOT_UNPAID
                + " order by paid_at " + direction + ", id limit :limit offset :offset",
            parameters, OrderRows::map);
        var total = named.queryForObject(
            "select count(*) from cartordering.orders where status in (:statuses) and " + NOT_UNPAID, parameters, Long.class);
        return new Page<>(OrderRows.hydrate(named, rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Map<OrderStatus, Long> counts() {
        var counts = new EnumMap<OrderStatus, Long>(OrderStatus.class);
        jdbc.query("select status, count(*) as total from cartordering.orders where " + NOT_UNPAID + " group by status",
            (RowCallbackHandler) rs -> counts.put(OrderStatus.valueOf(rs.getString("status")), rs.getLong("total")));
        return counts;
    }

    @Override
    public boolean update(Order order, OrderStatus expectedStatus) {
        return jdbc.update("""
            update cartordering.orders
            set status = ?, accepted_at = ?, preparing_at = ?, ready_at = ?, rejected_at = ?, cancelled_at = ?,
                cancel_reason = ?, status_reason = ?, preparation_minutes = ?, updated_at = ?
            where id = ? and status = ? and status <> 'PENDING_PAYMENT'
            """,
            order.status().name(), OrderRows.timestampOf(order.acceptedAt()), OrderRows.timestampOf(order.preparingAt()),
            OrderRows.timestampOf(order.readyAt()), OrderRows.timestampOf(order.rejectedAt()),
            OrderRows.timestampOf(order.cancelledAt()), OrderRows.cancelReasonName(order.cancelReason()),
            order.statusReason(), order.preparationMinutes(), Timestamp.from(order.updatedAt()), order.id(),
            expectedStatus.name()) == 1;
    }
}
