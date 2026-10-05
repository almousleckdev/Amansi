package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TenantOrderLabels;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class TenantOrderLabelsImpl extends JdbcOrderLabels implements TenantOrderLabels {

    TenantOrderLabelsImpl(JdbcTemplate jdbc) {
        super(jdbc);
    }
}
