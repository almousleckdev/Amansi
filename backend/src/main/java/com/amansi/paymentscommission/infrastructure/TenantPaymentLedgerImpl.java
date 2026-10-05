package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.TenantPaymentLedger;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class TenantPaymentLedgerImpl extends JdbcPaymentLedger implements TenantPaymentLedger {

    TenantPaymentLedgerImpl(JdbcTemplate jdbc) {
        super(jdbc);
    }
}
