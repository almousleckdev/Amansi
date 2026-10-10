package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.ReferralUnlockRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Repository
class JdbcReferralUnlockRepository implements ReferralUnlockRepository {

    private final JdbcTemplate jdbc;

    JdbcReferralUnlockRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean unlock(UUID customerId, Instant now) {
        return jdbc.update(
            "insert into referrals.unlock (customer_id, unlocked_at) values (?, ?) on conflict do nothing",
            customerId, Timestamp.from(now)) > 0;
    }
}
