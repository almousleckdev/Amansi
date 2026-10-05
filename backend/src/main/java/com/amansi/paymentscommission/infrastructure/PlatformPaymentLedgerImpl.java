package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.PlatformPaymentLedger;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class PlatformPaymentLedgerImpl extends JdbcPaymentLedger implements PlatformPaymentLedger {

    PlatformPaymentLedgerImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        super(adminJdbc);
    }
}
