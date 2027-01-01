package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderBusinessActivityReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcOrderBusinessActivityReader implements OrderBusinessActivityReader {

    private final JdbcTemplate jdbc;

    JdbcOrderBusinessActivityReader(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean hasOpenWork(UUID businessId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            """
            select exists (select 1 from cartordering.orders
                           where business_id = ? and status not in ('DELIVERED', 'SERVED', 'REJECTED', 'CANCELLED'))
                or exists (select 1 from cartordering.table_visit where business_id = ? and closed_at is null)
            """,
            Boolean.class, businessId, businessId));
    }
}
