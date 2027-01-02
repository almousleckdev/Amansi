package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.TableWatch;
import org.springframework.jdbc.core.RowMapper;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.UUID;

final class TableWatchRow {

    static final RowMapper<TableWatch> MAPPER = (rs, row) -> {
        var openingAt = rs.getTimestamp("opening_at");
        return new TableWatch(
            rs.getObject("id", UUID.class), rs.getObject("customer_id", UUID.class), rs.getObject("business_id", UUID.class),
            rs.getObject("location_id", UUID.class), rs.getString("business_name"), rs.getString("location_name"),
            rs.getObject("day", LocalDate.class), rs.getInt("party_size"), rs.getObject("from_time", LocalTime.class),
            rs.getObject("until_time", LocalTime.class), rs.getTimestamp("created_at").toInstant(),
            openingAt == null ? null : openingAt.toInstant());
    };

    private TableWatchRow() {
    }
}
