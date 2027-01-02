package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitOutcome;
import com.amansi.cartordering.domain.VisitClosing;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;

import static com.amansi.cartordering.infrastructure.OrderRows.instantOf;

final class TableVisitRows {

    static final String SELECT = """
        select id, business_id, location_id, table_id, table_number, customer_id, business_display_name, location_name,
               party_size, opened_at, cash_asked_at, closed_at, outcome, unpaid_minor_units, close_reason, closed_by
        from cartordering.table_visit
        """;

    private TableVisitRows() {
    }

    static TableVisit map(ResultSet rs, int rowNum) throws SQLException {
        var closedAt = rs.getTimestamp("closed_at");
        var closing = closedAt == null ? null : new VisitClosing(
            closedAt.toInstant(), TableVisitOutcome.valueOf(rs.getString("outcome")), rs.getLong("unpaid_minor_units"),
            rs.getString("close_reason"), rs.getObject("closed_by", UUID.class));
        return new TableVisit(
            rs.getObject("id", UUID.class), rs.getObject("business_id", UUID.class),
            rs.getObject("location_id", UUID.class), rs.getObject("table_id", UUID.class), rs.getInt("table_number"),
            rs.getObject("customer_id", UUID.class), rs.getString("business_display_name"), rs.getString("location_name"),
            rs.getInt("party_size"), rs.getTimestamp("opened_at").toInstant(), instantOf(rs.getTimestamp("cash_asked_at")),
            closing);
    }
}
