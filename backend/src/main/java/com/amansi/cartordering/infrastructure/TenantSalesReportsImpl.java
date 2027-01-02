package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TenantSalesReports;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class TenantSalesReportsImpl extends JdbcOrderReports implements TenantSalesReports {

    TenantSalesReportsImpl(JdbcTemplate jdbc) {
        super(jdbc, PAID_IN_APP_OR_CASH);
    }
}
