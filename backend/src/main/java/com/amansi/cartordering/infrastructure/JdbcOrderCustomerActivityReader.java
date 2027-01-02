package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderCustomerActivityReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcOrderCustomerActivityReader implements OrderCustomerActivityReader {

    private final JdbcTemplate jdbc;

    JdbcOrderCustomerActivityReader(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean hasOpenWork(UUID customerId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            """
            select exists (select 1 from cartordering.orders
                           where customer_id = ? and status not in ('DELIVERED', 'SERVED', 'REJECTED', 'CANCELLED'))
                or exists (select 1 from cartordering.table_visit_person
                           where customer_id = ? and left_at is null and not visit_closed)
            """,
            Boolean.class, customerId, customerId));
    }
}
