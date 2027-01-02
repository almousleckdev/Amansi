package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TenantOrderReports;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class TenantOrderReportsImpl extends JdbcOrderReports implements TenantOrderReports {

    TenantOrderReportsImpl(JdbcTemplate jdbc) {
        super(jdbc, PAID_IN_APP);
    }
}
