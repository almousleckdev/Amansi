package com.amansi.cartordering.infrastructure;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

final class ClosedVisitRows {

    private ClosedVisitRows() {
    }

    static void closeCompany(NamedParameterJdbcTemplate named, List<UUID> visitIds, Instant now) {
        var parameters = new MapSqlParameterSource("ids", visitIds).addValue("now", Timestamp.from(now));
        named.update(
            "update cartordering.table_visit_person set visit_closed = true where visit_id in (:ids)", parameters);
        named.update("""
            update cartordering.table_join_request set status = 'CLOSED', answered_at = :now
            where visit_id in (:ids) and status = 'WAITING'
            """, parameters);
        named.update("""
            update cartordering.table_call set closed_at = :now
            where visit_id in (:ids) and answered_at is null and closed_at is null
            """, parameters);
    }
}
