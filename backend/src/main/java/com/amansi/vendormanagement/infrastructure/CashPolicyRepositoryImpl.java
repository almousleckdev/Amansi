package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.CashPolicyRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class CashPolicyRepositoryImpl implements CashPolicyRepository {

    private final JdbcTemplate jdbc;

    CashPolicyRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean staffMayCollect(UUID businessId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from vendormanagement.cash_policy where business_id = ? and staff_may_collect)",
            Boolean.class, businessId));
    }

    @Override
    public void setStaffMayCollect(UUID businessId, boolean allowed) {
        jdbc.update("""
            insert into vendormanagement.cash_policy (business_id, staff_may_collect) values (?, ?)
            on conflict (business_id) do update set staff_may_collect = excluded.staff_may_collect
            """, businessId, allowed);
    }
}
