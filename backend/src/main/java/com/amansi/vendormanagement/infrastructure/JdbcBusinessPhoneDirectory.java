package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.BusinessPhoneDirectory;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class JdbcBusinessPhoneDirectory implements BusinessPhoneDirectory {

    private final JdbcTemplate transactionalJdbc;
    private final JdbcTemplate adminJdbc;

    JdbcBusinessPhoneDirectory(JdbcTemplate transactionalJdbc, @Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.transactionalJdbc = transactionalJdbc;
        this.adminJdbc = adminJdbc;
    }

    @Override
    public boolean usedByAnother(@Nullable TenantId businessId, PhoneNumber phoneNumber) {
        transactionalJdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))::text", String.class,
            "business-phone:" + phoneNumber.value());
        return Boolean.TRUE.equals(adminJdbc.queryForObject("""
            select exists (
                select 1 from vendormanagement.business
                where business_phone_number = ? and status <> 'DELETED' and id is distinct from ?::uuid)
            """, Boolean.class, phoneNumber.value(), businessId == null ? null : businessId.value().toString()));
    }
}
