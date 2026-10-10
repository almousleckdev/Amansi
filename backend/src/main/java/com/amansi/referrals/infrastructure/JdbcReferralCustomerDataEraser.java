package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.ReferralCustomerDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcReferralCustomerDataEraser implements ReferralCustomerDataEraser {

    private final JdbcTemplate jdbc;

    JdbcReferralCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.update(
            "update referrals.invitation set status = 'REVOKED', revoked_at = now(), revoked_reason = 'account deleted' where inviter_customer_id = ? and status = 'ACTIVE'",
            customerId);
    }
}
