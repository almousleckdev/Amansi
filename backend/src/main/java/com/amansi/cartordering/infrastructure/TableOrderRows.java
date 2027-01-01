package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.CancelReason;
import com.amansi.cartordering.domain.PaymentMethod;
import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TableOrderProgress;
import com.amansi.cartordering.domain.TableOrderStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

import static com.amansi.cartordering.infrastructure.OrderRows.instantOf;

final class TableOrderRows {

    static final String SELECT = """
        select id, visit_id, customer_id, business_id, location_id, business_display_name, location_name, business_logo_url,
               reference, payment_method, total_minor_units, currency, placed_at, paid_at, status, accepted_at, preparing_at,
               served_at, rejected_at, cancelled_at, cancel_reason, status_reason, updated_at
        from cartordering.orders
        """;

    private TableOrderRows() {
    }

    static TableOrder map(ResultSet rs, int rowNum) throws SQLException {
        var cancelReason = rs.getString("cancel_reason");
        var progress = new TableOrderProgress(
            TableOrderStatus.valueOf(rs.getString("status")), instantOf(rs.getTimestamp("accepted_at")),
            instantOf(rs.getTimestamp("preparing_at")), instantOf(rs.getTimestamp("served_at")),
            instantOf(rs.getTimestamp("rejected_at")), instantOf(rs.getTimestamp("cancelled_at")),
            cancelReason == null ? null : CancelReason.valueOf(cancelReason), rs.getString("status_reason"),
            rs.getTimestamp("updated_at").toInstant());
        return new TableOrder(
            rs.getObject("id", UUID.class), rs.getObject("visit_id", UUID.class), rs.getObject("customer_id", UUID.class),
            rs.getObject("business_id", UUID.class), rs.getObject("location_id", UUID.class),
            rs.getString("business_display_name"), rs.getString("location_name"), rs.getString("business_logo_url"),
            rs.getString("reference"), PaymentMethod.valueOf(rs.getString("payment_method")),
            Money.of(rs.getLong("total_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))), List.of(),
            rs.getTimestamp("placed_at").toInstant(), instantOf(rs.getTimestamp("paid_at")), progress);
    }

    static List<TableOrder> withLines(NamedParameterJdbcTemplate named, List<TableOrder> orders) {
        var currencies = orders.stream().collect(Collectors.toMap(TableOrder::id, order -> order.total().currency()));
        var lines = OrderLineRows.linesOf(named, currencies);
        return orders.stream().map(order -> order.withLines(lines.getOrDefault(order.id(), List.of()))).toList();
    }
}
