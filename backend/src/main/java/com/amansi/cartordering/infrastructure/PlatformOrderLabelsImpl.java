package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.PlatformOrderLabels;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class PlatformOrderLabelsImpl extends JdbcOrderLabels implements PlatformOrderLabels {

    PlatformOrderLabelsImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        super(adminJdbc);
    }
}
